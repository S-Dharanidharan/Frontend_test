#include "frontend/trajectory_planner.hpp"

namespace enstein_frontend {

TrajectoryPlanner::TrajectoryPlanner(QObject *parent,
                                     rclcpp::Node::SharedPtr trajectoryPlannerNode,
                                     rclcpp::Node::SharedPtr moveitHandlerNode)
    : QObject(parent),
      m_moveitHandler{std::make_shared<enstein_robot_controller::MoveitHandler>(std::move(moveitHandlerNode))},
      m_trajectoryPlannerNode(std::move(trajectoryPlannerNode)),
      m_filePath("") {
  if (m_moveitHandler == nullptr) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::MOVEIT_HANDLER_NOT_INITIALIZED);
    return;
  }

  auto res = m_moveitHandler->initialize();
  if (!res) {
    qCritical() << "Moveit handler not initialized. Exiting application.";
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::MOVEIT_HANDLER_NOT_INITIALIZED);
    return;
  }
  initJointSubsciber();
  m_waypoints.clear();

  setIsRobotConnected(true);
}

TrajectoryPlanner::~TrajectoryPlanner() {
  m_isRobotConnected = false;
  m_moveitHandler.reset();
  m_waypoints.clear();
}

void TrajectoryPlanner::initJointSubsciber() {
  m_callbackGroup = m_trajectoryPlannerNode->create_callback_group(rclcpp::CallbackGroupType::MutuallyExclusive);

  rclcpp::SubscriptionOptions options;
  options.callback_group = m_callbackGroup;

  auto kqos = rclcpp::SensorDataQoS().keep_last(5);

  m_jointSubscription = rclcpp::create_subscription<sensor_msgs::msg::JointState>(
    m_trajectoryPlannerNode,
    "/joint_states",
    kqos,
    std::bind(
      &TrajectoryPlanner::jointSubsCallback,
      this,
      std::placeholders::_1),
    options
  );
}

// ***************GETTERS***************
uint16_t TrajectoryPlanner::numWaypoints() {
  // TODO: rudh implement this
}

uint16_t TrajectoryPlanner::currentWaypointIndex() const { return m_currentWaypointIndex; }

bool TrajectoryPlanner::isPlannerReady() const { return m_isPlannerReady; }

bool TrajectoryPlanner::isRobotConnected() const { return m_isRobotConnected; }

QString TrajectoryPlanner::filePath() const { return m_filePath; }

// ***************SETTERS***************

void TrajectoryPlanner::setNumWaypoints() {
  // TODO: Implement this
  emit numWaypointsChanged(m_numWaypoints);
}

void TrajectoryPlanner::setCurrentWaypointIndex(uint16_t currentWaypointIndex) {
  if (currentWaypointIndex != m_currentWaypointIndex) {
    m_currentWaypointIndex = currentWaypointIndex;
    emit currentWaypointIndexChanged(m_currentWaypointIndex);
  }
}

void TrajectoryPlanner::setIsPlannerReady(bool isPlannerReady) {
  if (isPlannerReady != m_isPlannerReady) {
    m_isPlannerReady = isPlannerReady;
    emit isPlannerReadyChanged(m_isPlannerReady);
  }
}

void TrajectoryPlanner::setIsRobotConnected(bool isRobotConnected) {
  if (isRobotConnected != m_isRobotConnected) {
    m_isRobotConnected = isRobotConnected;
    qDebug() << "isRobotConnected: " << m_isRobotConnected;
    emit isRobotConnectedChanged(m_isRobotConnected);
  }
}

void TrajectoryPlanner::setFilePath(const QString &filePath) {
  if (filePath != m_filePath) {
    m_filePath = filePath;
    emit filePathChanged(m_filePath);
  }
}

void TrajectoryPlanner::setJointAngles() {
  auto jointAngles = m_moveitHandler->getCurrentJointAngles();

  if (jointAngles.size() != globals::NUM_JOINTS) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::INVALID_JOINT_ANGLES);
    return;
  }

  for (uint8_t i = 0; i < globals::NUM_JOINTS; i++) {
    m_joint_angles.at(i) = jointAngles.at(i);
  }
  emit jointAnglesChanged();
}

void TrajectoryPlanner::setCycleOffset(const QVariantList &cycle_offset) {
  if (cycle_offset.size() != globals::NUM_JOINTS) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::INVALID_JOINT_ANGLES);
    return;
  }

  for (uint8_t i = 0; i < globals::NUM_JOINTS; i++) {
    m_cycle_offset.at(i) = cycle_offset.at(i).toDouble();
  }
}

void TrajectoryPlanner::setCycleOffsetArray(const QVariantList &cycle_offset) {
  if (cycle_offset.size() != globals::NUM_JOINTS) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::INVALID_JOINT_ANGLES);
    return;
  }

  for (uint8_t i = 0; i < globals::NUM_JOINTS; i++) {
    m_cycle_offset.at(i) = cycle_offset.at(i).toDouble();
  }
}

QVariantList TrajectoryPlanner::cycleOffset() const {
  QVariantList cycle_offset;
  for (uint8_t i = 0; i < globals::NUM_JOINTS; i++) {
    cycle_offset.append(m_cycle_offset.at(i));
  }
  return cycle_offset;
}

std::array<double, globals::NUM_JOINTS> TrajectoryPlanner::getCycleOffsetArray() const { return m_cycle_offset; }

// ***************HELPER FUNCTIONS***************
std::expected<bool, globals::TrajectoryPlannerError> TrajectoryPlanner::planAndExecuteTrajectory(
  const std::map<uint16_t, enstein_robot_controller::Waypoint> &waypoints) {
  if (waypoints.empty()) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::NO_DATA_FOUND);
    return std::unexpected(globals::TrajectoryPlannerError::NO_DATA_FOUND);
  }

  std::jthread plan_thread([this, waypoints]() -> void {
    auto result = m_moveitHandler->planSequence(waypoints);
    if (!result) {
      QMetaObject::invokeMethod(this, [this]() { emit trajectoryPlannerError(globals::TrajectoryPlannerError::PLAN_AND_EXECUTE_FAILED); });
      return;
    }
  });
  plan_thread.detach();
  return true;
}

// ***************SLOTS***************

bool TrajectoryPlanner::addWaypoint(
    const uint16_t &index, const int &planner_id, const double &vel_scaling, const double &acc_scaling, const QString &comment) {

  if(m_waypoints.contains(index)) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::WAYPOINT_ALREADY_EXISTS);
    RCLCPP_ERROR(rclcpp::get_logger("TrajectoryPlanner"), "Waypoint already exists");
    return false;
  }

  if (index < 0) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::INVALID_WAYPOINT_INDEX);
    RCLCPP_ERROR(rclcpp::get_logger("TrajectoryPlanner"), "Invalid waypoint index");
    return false;
  }
  if (m_moveitHandler == nullptr) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::MOVEIT_HANDLER_NOT_INITIALIZED);
    RCLCPP_ERROR(rclcpp::get_logger("TrajectoryPlanner"), "Moveit handler not initialized");
    return false;
  }

  auto joint_angles = m_moveitHandler->getCurrentJointAngles();
  if (joint_angles.size() != globals::NUM_JOINTS) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::INVALID_JOINT_ANGLES);
    RCLCPP_ERROR(rclcpp::get_logger("TrajectoryPlanner"), "Invalid joint angles");
    return false;
  }

  if (vel_scaling < 0.0 || vel_scaling > 1.0) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::INVALID_VELOCITY_SCALING);
    RCLCPP_ERROR(rclcpp::get_logger("TrajectoryPlanner"), "Invalid velocity scaling");
    return false;
  }

  if (acc_scaling < 0.0 || acc_scaling > 1.0) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::INVALID_ACCELERATION_SCALING);
    RCLCPP_ERROR(rclcpp::get_logger("TrajectoryPlanner"), "Invalid acceleration scaling");
    return false;
  }

  if (planner_id < 0 || planner_id > 2) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::INVALID_PLANNER_ID);
    RCLCPP_ERROR(rclcpp::get_logger("TrajectoryPlanner"), "Invalid planner id");
    return false;
  }

  enstein_robot_controller::Waypoint waypoint{};
  waypoint.index = index;
  waypoint.vel_scaling = vel_scaling;
  waypoint.acc_scaling = acc_scaling;

  switch (planner_id) {
    case 0:
      waypoint.planner_id = enstein_robot_controller::PlannerId::PTP;
      break;
    case 1:
      waypoint.planner_id = enstein_robot_controller::PlannerId::LIN;
      break;
    case 2:
      waypoint.planner_id = enstein_robot_controller::PlannerId::CIRC;
      break;
    default:
      waypoint.planner_id = enstein_robot_controller::PlannerId::PTP;
      break;
  }

  waypoint.joint_angles = joint_angles;
  waypoint.comment = comment;

  // add waypoint to map stack
  m_waypoints.insert({index, waypoint});
  // TODO: fix this
  setNumWaypoints();
  emit numWaypointsChanged(m_numWaypoints);
  emit waypointAdded();
  emit fileSaved();
  return true;
}

bool TrajectoryPlanner::saveAllWaypoints() {
  // TODO: implement
  emit fileSaved();
  return true;
}

bool TrajectoryPlanner::loadAllWaypointsFromHDF5File() {
  // TODO: implement this
  setNumWaypoints();
  emit numWaypointsChanged(m_numWaypoints);
  emit waypointsLoaded();
  return true;
}

QVariantList TrajectoryPlanner::getWaypointsAsQVariantList() {
  QVariantList waypoints_list;
  for(const auto &[index, waypoint] : m_waypoints) {
    QVariantMap waypoint_map;
    waypoint_map["index"] = index;
    waypoint_map["pathType"] = static_cast<int>(waypoint.planner_id);
    waypoint_map["vel_scaling"] = waypoint.vel_scaling;
    waypoint_map["acc_scaling"] = waypoint.acc_scaling;
    waypoint_map["comment"] = waypoint.comment;
    waypoints_list.append(waypoint_map);
  }
  return waypoints_list;
}

std::vector<double> TrajectoryPlanner::convertToStdVector(const QVariantList &values) {
  std::vector<double> result;
  result.reserve(values.size());
  for (const auto &val : values) {
    // Use toString() and then convert to double to preserve full precision
    // This prevents implicit rounding that might happen with toDouble() directly
    bool ok = false;
    double value = val.toString().toDouble(&ok);
    if (!ok) {
      // Fall back to direct conversion if toString fails
      value = val.toDouble();
    }
    result.push_back(value);
  }
  return result;
}

QVariantList TrajectoryPlanner::calculateFK(const QVariantList &jointValues) {
  QVariantList result;

  if (m_moveitHandler == nullptr) {
    qDebug("Cannot calculate FK: Invalid joint values or MoveitHandler not available");
    return result;
  }

  try {
    // Convert QVariantList to std::vector
    auto stdJoints = convertToStdVector(jointValues);

    // Calculate FK
    auto pose = m_moveitHandler->computeonlyFK(stdJoints);
    result = convertToQVariantList(pose);
    return result;

  } catch (const std::exception &e) {
    qDebug("FK calculation error: %s", e.what());
    return result;
  }
}

QVariantList TrajectoryPlanner::convertToQVariantList(const std::vector<double> &values) {
  QVariantList result;
  for (const double &value : values) {
    result.append(QVariant(value));
  }
  return result;
}

QVariantList TrajectoryPlanner::calculateIK(const QVariantList &poseValues) {
  QVariantList result;

  if (m_moveitHandler == nullptr) {
    qDebug("Cannot calculate IK: Invalid pose values or MoveitHandler not available");
    return result;
  }

  try {
    // Convert QVariantList to std::vector
    auto stdPose = convertToStdVector(poseValues);

    // Try to compute IK (this will generate a plan but we just need the joint values)
    auto plan = m_moveitHandler->computeonlyIK(stdPose);

    // Convert to QVariantList
    result = convertToQVariantList(plan);

    return result;
  } catch (const std::exception &e) {
    qDebug("IK calculation error: %s", e.what());
    return result;
  }
}

bool TrajectoryPlanner::jogRobot(const QVariantList &joint_angles) {
  if (m_moveitHandler == nullptr) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::MOVEIT_HANDLER_NOT_INITIALIZED);
    return false;
  }

  if (joint_angles.size() != globals::NUM_JOINTS) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::INVALID_JOINT_ANGLES);
    return false;
  }

  std::array<double, globals::NUM_JOINTS> joint_angles_array{0.0, 0.0, 0.0, 0.0, 0.0, 0.0};

  for (uint8_t i = 0; i < globals::NUM_JOINTS; i++) {
    joint_angles_array.at(i) = joint_angles.at(i).toDouble();
  }

  auto success = m_moveitHandler->jogRobot(joint_angles_array);
  if (!success) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::JOG_ROBOT_FAILED);
    return false;
  }

  return true;
}

bool TrajectoryPlanner::jogRobot(
    const double &dx, const double &dy, const double &dz, const double &droll, const double &dpitch, const double &dyaw) {
  if (m_moveitHandler == nullptr) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::MOVEIT_HANDLER_NOT_INITIALIZED);
    return false;
  }

  auto success = m_moveitHandler->jogRobot(dx, dy, dz, droll, dpitch, dyaw);
  if (!success) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::JOG_ROBOT_FAILED);
    return false;
  }

  return true;
}

bool TrajectoryPlanner::planAndExecute() {
  if (m_moveitHandler == nullptr) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::MOVEIT_HANDLER_NOT_INITIALIZED);
    return false;
  }

  if (m_waypoints.empty() || m_waypoints.size() != numWaypoints()) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::NO_DATA_FOUND);
    return false;
  }

  auto result = planAndExecuteTrajectory(m_waypoints);
  if (!result) {
    emit trajectoryPlannerError(result.error());
    return false;
  }

  return true;
}

bool TrajectoryPlanner::moveRobotToWaypoint(const uint16_t &index) {
  std::map<uint16_t, enstein_robot_controller::Waypoint> waypoints;
  enstein_robot_controller::Waypoint cycle_offset_waypoint{};
  cycle_offset_waypoint.joint_angles = {0.0, 0.0, 1.5704, 0.0, -1.5704, 0.0};
  // TODO: fix this
  const auto cycle_offset = this->getCycleOffsetArray();

  for (uint8_t i = 0; i < globals::NUM_JOINTS; i++) {
    cycle_offset_waypoint.joint_angles.at(i) = cycle_offset.at(i);
  }
  cycle_offset_waypoint.planner_id = enstein_robot_controller::PlannerId::PTP;
  cycle_offset_waypoint.vel_scaling = 0.5;
  cycle_offset_waypoint.acc_scaling = 0.3;
  cycle_offset_waypoint.index = 65535;  // last waypoint index

  waypoints.insert({65535, cycle_offset_waypoint});

  auto result = planAndExecuteTrajectory(waypoints);
  if (!result) {
    emit trajectoryPlannerError(result.error());
    return false;
  }

  return true;
}

void TrajectoryPlanner::jointSubsCallback(const sensor_msgs::msg::JointState &msg) {
  for (uint8_t i = 0; i < globals::NUM_JOINTS; i++) {
    m_joint_angles[i] = msg.position[i];
  }
  emit jointAnglesChanged();
}

bool TrajectoryPlanner::saveCycleOffset() {
  if (m_moveitHandler == nullptr) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::MOVEIT_HANDLER_NOT_INITIALIZED);
    return false;
  }

  // Get current joint angles from the robot
  auto joint_angles = m_moveitHandler->getCurrentJointAngles();

  // Store current robot position as cycle offset
  for (uint8_t i = 0; i < globals::NUM_JOINTS; i++) {
    m_cycle_offset.at(i) = joint_angles.at(i);
  }

  // NOTE: HDF5 persistence can be added later if needed
  // This would require adding cycle offset support to HDF5Handler

  return true;
}

QVariantList TrajectoryPlanner::jointAngles() const {
  QVariantList joint_angles;

  if (m_joint_angles.size() != globals::NUM_JOINTS) {
    emit trajectoryPlannerError(globals::TrajectoryPlannerError::INVALID_JOINT_ANGLES);
  }
  for (uint8_t i = 0; i < globals::NUM_JOINTS; i++) {
    joint_angles.append(m_joint_angles[i]);
  }
  return joint_angles;
}

}  // namespace enstein_frontend