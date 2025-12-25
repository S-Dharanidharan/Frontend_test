#include "frontend/hdf5_handler.hpp"
#include <QFileInfo>
#include <QDir>

namespace enstein_frontend {

  Hdf5Handler::Hdf5Handler(rclcpp::Node::SharedPtr hdf5HandlerNode) : 
    m_hdf5HandlerNode(std::move(hdf5HandlerNode)),
    m_filePath(""), m_isFileOpen(false), m_hdf5File(std::make_unique<H5::H5File>()) {
    if(!m_hdf5File) {
      m_hdf5File = nullptr;
    }
  }

  Hdf5Handler::~Hdf5Handler() {
    auto result = closeFile();
    if(!result) {
      qDebug() << "Failed to close file: " << result.error();
    }
  }

  /***************FILE OPERATIONS***************/
  void Hdf5Handler::setFilePath(const QString &filePath) {
    if(m_filePath != filePath) {
      m_filePath = filePath;
    }
  }

  void Hdf5Handler::setIsFileOpen(bool isFileOpen) {
    if(m_isFileOpen != isFileOpen) {
      m_isFileOpen = isFileOpen;
    }
  }

  QString Hdf5Handler::filePath() const {
    return m_filePath;
  }

  bool Hdf5Handler::isFileOpen() const {
    return m_isFileOpen;
  }

  std::expected<bool, FileHandlingError> Hdf5Handler::createEmptyFile(const QString &filePath) {
    auto result = false;
    this->setFilePath(filePath);
    if(m_isFileOpen) {
      m_hdf5File->close();
      m_isFileOpen = false;
    }
    // Ensure parent directory exists
    QFileInfo fileInfo(m_filePath);
    QDir parentDir = fileInfo.absoluteDir();
    if (!parentDir.exists()) {
      qDebug() << "Creating parent directory:" << parentDir.absolutePath();
      if (!parentDir.mkpath(".")) {
        qDebug() << "Failed to create parent directory:" << parentDir.absolutePath();
        return std::unexpected(FileHandlingError::FILE_NOT_FOUND);
      }
    }
    if(QFile::exists(m_filePath)) {
      m_hdf5File = std::make_unique<H5::H5File>(m_filePath.toStdString(), H5F_ACC_RDWR);
      if(H5Lexists(m_hdf5File->getId(), "/user", H5P_DEFAULT) > 0) {
        m_hdf5File->unlink("/user");

        m_hdf5File->createGroup("/user");
      }
    } else {
      m_hdf5File = std::make_unique<H5::H5File>(m_filePath.toStdString(), H5F_ACC_TRUNC);
      m_hdf5File->createGroup("/user");
    }

    m_isFileOpen = true;
    result = true;
    qDebug() << "Empty HDF5 file created:" << m_filePath;
    return result;
  }

  // First set file path, then open file
  std::expected<bool, FileHandlingError> Hdf5Handler::openFile(const QString &filePath) {
    auto result = false;
    this->setFilePath(filePath);
    if(m_isFileOpen) {
      m_hdf5File->close();
      m_isFileOpen = false;
    }
    
    // Check if file path is empty
    if(m_filePath.isEmpty()) {
      qDebug() << "File path empty: Set file path first"; 
      return std::unexpected(FileHandlingError::FILE_NOT_FOUND);
    }
    
    try {
      // Ensure parent directory exists
      QFileInfo fileInfo(m_filePath);
      QDir parentDir = fileInfo.absoluteDir();
      if (!parentDir.exists()) {
        qDebug() << "Creating parent directory:" << parentDir.absolutePath();
        if (!parentDir.mkpath(".")) {
          qDebug() << "Failed to create parent directory:" << parentDir.absolutePath();
          return std::unexpected(FileHandlingError::FILE_NOT_FOUND);
        }
      }
      
      if(QFile::exists(m_filePath)) {
        qDebug() << "Opening existing HDF5 file:" << m_filePath;
        m_hdf5File = std::make_unique<H5::H5File>(m_filePath.toStdString(), H5F_ACC_RDWR);
        
        // Verify required groups exist
        if (H5Lexists(m_hdf5File->getId(), "/user", H5P_DEFAULT) <= 0) {
          qDebug() << "Creating user group in existing file";
          m_hdf5File->createGroup("/user");
        }
        
        result = true;
      } else {
        qDebug() << "Creating new HDF5 file:" << m_filePath;
        m_hdf5File = std::make_unique<H5::H5File>(m_filePath.toStdString(), H5F_ACC_TRUNC);
        
        // Create required groups
        qDebug() << "Creating user group in new file";
        m_hdf5File->createGroup("/user");
        result = true;
      }
      
      m_isFileOpen = true;
      qDebug() << "HDF5 file successfully opened/created:" << m_filePath;
      
    } catch (const H5::Exception& e) {
      qDebug() << "HDF5 exception occurred:" << QString::fromStdString(e.getDetailMsg());
      m_isFileOpen = false;
      m_hdf5File = nullptr;
      return std::unexpected(FileHandlingError::FILE_NOT_FOUND);
    } catch (const std::exception& e) {
      qDebug() << "Standard exception occurred:" << QString::fromStdString(e.what());
      m_isFileOpen = false;
      m_hdf5File = nullptr;
      return std::unexpected(FileHandlingError::FILE_NOT_FOUND);
    }
    
    return result;
  }

  std::expected<bool, FileHandlingError> Hdf5Handler::closeFile() {
    if(!m_isFileOpen) {
      qDebug() << "File not open";
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }

    try {
      if (m_hdf5File && m_hdf5File->getId() != H5I_INVALID_HID) {
        m_hdf5File->close();
        qDebug() << "HDF5 file successfully closed";
      }
      m_isFileOpen = false;
      m_hdf5File = nullptr;
      return true; // Return success after successfully closing the file
    } catch (const H5::Exception& e) {
      qDebug() << "HDF5 exception during close:" << QString::fromStdString(e.getDetailMsg());
      m_isFileOpen = false;
      m_hdf5File = nullptr;
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    } catch (const std::exception& e) {
      qDebug() << "Standard exception during close:" << QString::fromStdString(e.what());
      m_isFileOpen = false;
      m_hdf5File = nullptr;
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }
  }

  std::expected<bool, FileHandlingError> Hdf5Handler::checkFileExists() const {
    auto result = false;
    if(m_filePath.isEmpty() || !QFile::exists(m_filePath)) {
      qDebug() << "File path empty or file does not exist: " << m_filePath; 
      return std::unexpected(FileHandlingError::FILE_NOT_FOUND);
    }

    result = true;
    return result;
  }

  /***************WAYPOINT OPERATIONS***************/

  std::expected<bool, FileHandlingError> Hdf5Handler::saveWaypointToH5File(const enstein_robot_controller::Waypoint &waypoint) {
    auto result = false;
    if(!m_isFileOpen || m_hdf5File == nullptr || !QFile::exists(m_filePath)) {
      qDebug() << "File not open or file does not exist";
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }

    // Check if the waypoint already exists
    std::string groupPath = "/user/goal_" + std::to_string(waypoint.index);
    if(H5Lexists(m_hdf5File->getId(), groupPath.c_str(), H5P_DEFAULT) > 0) {
      qDebug() << "Waypoint already exists";
      auto updateResult = updateWaypointInH5File(waypoint);
      if(!updateResult) {
        qDebug() << "Failed to update waypoint";
        return std::unexpected(FileHandlingError::WAYPOINT_NOT_UPDATED);
      }
      result = true;
      return result; // Return immediately after successful update
    }

    // Create a new waypoint group
    H5::Group group = m_hdf5File->createGroup(groupPath);

    // Add metadata attributes to the group
    H5::DataSpace scalarSpace = H5::DataSpace(H5S_SCALAR);

    H5::Attribute indexAttr = group.createAttribute("index", H5::PredType::NATIVE_UINT16, scalarSpace);
    indexAttr.write(H5::PredType::NATIVE_UINT16, &waypoint.index);

    // Add joint angles attribute
    const hsize_t dims[1] = {static_cast<hsize_t>(waypoint.joint_angles.size())};
    H5::DataSpace jointAnglesSpace = H5::DataSpace(1, dims);
    H5::Attribute jointAnglesAttr = group.createAttribute("joint_angles", H5::PredType::NATIVE_DOUBLE, jointAnglesSpace);
    jointAnglesAttr.write(H5::PredType::NATIVE_DOUBLE, waypoint.joint_angles.data());
    
    // Debug: Print the joint angles being written
    qDebug() << "Writing joint angles for waypoint" << waypoint.index << ":";
    for (size_t i = 0; i < waypoint.joint_angles.size(); ++i) {
      qDebug() << "  Joint" << i << ":" << waypoint.joint_angles[i];
    }

    // Add planner ID attribute
    H5::Attribute plannerIdAttr = group.createAttribute("planner_id", H5::PredType::NATIVE_UINT8, scalarSpace);
    plannerIdAttr.write(H5::PredType::NATIVE_UINT8, &waypoint.planner_id);

    // Add scalar attributes
    H5::Attribute velocityAttr = group.createAttribute("vel_scaling", H5::PredType::NATIVE_DOUBLE, scalarSpace);
    velocityAttr.write(H5::PredType::NATIVE_DOUBLE, &waypoint.vel_scaling);

    H5::Attribute accelerationAttr = group.createAttribute("acc_scaling", H5::PredType::NATIVE_DOUBLE, scalarSpace);
    accelerationAttr.write(H5::PredType::NATIVE_DOUBLE, &waypoint.acc_scaling);

    // Add comment attribute
    H5::Attribute commentAttr = group.createAttribute("comment", H5::StrType(H5::PredType::C_S1, MAX_STRING_LENGTH), scalarSpace);
    commentAttr.write(H5::StrType(H5::PredType::C_S1, MAX_STRING_LENGTH), waypoint.comment.toStdString().c_str());

    result = true;
    qDebug() << "Waypoint added to HDF5 file";
    return result;
  }
  
  std::expected<bool, FileHandlingError> Hdf5Handler::saveAllWaypointsToH5File(std::map<uint16_t, enstein_robot_controller::Waypoint> &waypoints) {
    auto result = false;
    if(!m_isFileOpen || m_hdf5File == nullptr || !QFile::exists(m_filePath)) {
      qDebug() << "File not open or file does not exist";
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }
    for(auto &[index, waypoint] : waypoints) {
      std::string groupPath = "/user/goal_" + std::to_string(index);
      if(H5Lexists(m_hdf5File->getId(), groupPath.c_str(), H5P_DEFAULT) > 0) {
        auto plannerId = getPlannerId(index);
        auto velocity = getVelocity(index);
        auto acceleration = getAcceleration(index);
        auto jointAngles = getJointValues(index);
        auto comment = getComment(index);
        if(plannerId != waypoint.planner_id || velocity != waypoint.vel_scaling 
          || acceleration != waypoint.acc_scaling || jointAngles != waypoint.joint_angles || comment != waypoint.comment) {
          auto updateResult = updateWaypointInH5File(waypoint);
          if(!updateResult) {
            qDebug() << "Failed to update waypoint";
            return std::unexpected(FileHandlingError::WAYPOINT_NOT_UPDATED);
          }
          qDebug() << "Waypoint updated";
        }
        else {
          qDebug() << "Waypoint upto date";
        }
      }
      else {
        auto addResult = saveWaypointToH5File(waypoint);
        if(!addResult) {
          qDebug() << "Failed to add waypoint";
          return std::unexpected(FileHandlingError::WAYPOINT_NOT_ADDED);
        }
        qDebug() << "Waypoint added";
      }
    }
    result = true;
    qDebug() << "All Waypoints Saved to HDF5 file";
    return result;
  }

  std::expected<bool, FileHandlingError> Hdf5Handler::removeWaypointFromH5File(const uint16_t &index) {
    auto result = false;
    if(!m_isFileOpen || m_hdf5File == nullptr || !QFile::exists(m_filePath)) {
      qDebug() << "File not open or file does not exist";
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }

    std::string groupPath = "/user/goal_" + std::to_string(index);
    if(H5Lexists(m_hdf5File->getId(), groupPath.c_str(), H5P_DEFAULT) > 0) {
      m_hdf5File->unlink(groupPath);
      result = true;
    } else {
      qDebug() << "Waypoint does not exist";
      return std::unexpected(FileHandlingError::WAYPOINT_NOT_REMOVED);
    }

    return result;
  }

  std::expected<bool, FileHandlingError> Hdf5Handler::updateWaypointInH5File(const enstein_robot_controller::Waypoint &waypoint) {
    auto result = false;
    if(!m_isFileOpen || m_hdf5File == nullptr || !QFile::exists(m_filePath)) {
      qDebug() << "File not open or file does not exist";
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }

    std::string groupPath = "/user/goal_" + std::to_string(waypoint.index);
    if(H5Lexists(m_hdf5File->getId(), groupPath.c_str(), H5P_DEFAULT) > 0) {
      m_hdf5File->unlink(groupPath);

      H5::Group group = m_hdf5File->createGroup(groupPath);

      // Add data space
      H5::DataSpace scalarSpace = H5::DataSpace(H5S_SCALAR);

      // Add index attribute
      H5::Attribute indexAttr = group.createAttribute("index", H5::PredType::NATIVE_UINT16, scalarSpace);
      indexAttr.write(H5::PredType::NATIVE_UINT16, &waypoint.index);

      // Add joint angles attribute
      const hsize_t dims[1] = {static_cast<hsize_t>(waypoint.joint_angles.size())};
      H5::DataSpace jointAnglesSpace = H5::DataSpace(1, dims);
      H5::Attribute jointAnglesAttr = group.createAttribute("joint_angles", H5::PredType::NATIVE_DOUBLE, jointAnglesSpace);
      jointAnglesAttr.write(H5::PredType::NATIVE_DOUBLE, waypoint.joint_angles.data());

      // Add planner ID attribute
      H5::Attribute plannerIdAttr = group.createAttribute("planner_id", H5::PredType::NATIVE_UINT8, scalarSpace);
      plannerIdAttr.write(H5::PredType::NATIVE_UINT8, &waypoint.planner_id);

      // Add scalar attributes
      H5::Attribute velocityAttr = group.createAttribute("vel_scaling", H5::PredType::NATIVE_DOUBLE, scalarSpace);
      velocityAttr.write(H5::PredType::NATIVE_DOUBLE, &waypoint.vel_scaling);

      H5::Attribute accelerationAttr = group.createAttribute("acc_scaling", H5::PredType::NATIVE_DOUBLE, scalarSpace);
      accelerationAttr.write(H5::PredType::NATIVE_DOUBLE, &waypoint.acc_scaling);

      // Add comment attribute
      H5::Attribute commentAttr = group.createAttribute("comment", H5::StrType(H5::PredType::C_S1, MAX_STRING_LENGTH), scalarSpace);
      commentAttr.write(H5::StrType(H5::PredType::C_S1, MAX_STRING_LENGTH), waypoint.comment.toStdString().c_str());

      result = true;
      qDebug() << "Waypoint updated in HDF5 file";
    } else {
      qDebug() << "Waypoint does not exist";
      return std::unexpected(FileHandlingError::WAYPOINT_NOT_FOUND);
    }

    return result;
  }

  std::expected<bool, FileHandlingError> Hdf5Handler::clearAllWaypointsFromH5File() {
    auto result = false;
    if(!m_isFileOpen || m_hdf5File == nullptr || !QFile::exists(m_filePath)) {
      qDebug() << "File not open or file does not exist";
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }

    m_hdf5File->unlink("/user");
    m_hdf5File->createGroup("/user");
    result = true;
    qDebug() << "All waypoints cleared from HDF5 file";
    return result;
  }

  std::expected<std::map<uint16_t, enstein_robot_controller::Waypoint>, FileHandlingError> Hdf5Handler::getAllWaypoints() const {
    auto result = std::map<uint16_t, enstein_robot_controller::Waypoint>();
    if(!m_isFileOpen || m_hdf5File == nullptr || !QFile::exists(m_filePath)) {
      qDebug() << "File not open or file does not exist";
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }

    auto goalCount = getGoalCount();
    if(!goalCount) {
      qDebug() << "Failed to get goal count";
      return std::unexpected(FileHandlingError::NO_WAYPOINTS_FOUND);
    }
    for(uint16_t i = 0; i < goalCount.value(); i++) {
      auto waypoint = getWaypoint(i);
      if(!waypoint) {
        qDebug() << "Failed to get waypoint";
        return std::unexpected(FileHandlingError::WAYPOINT_NOT_FOUND);
      }
      result.insert({i, waypoint.value()});
    }

    return result;
  }

  std::expected<enstein_robot_controller::Waypoint, FileHandlingError> Hdf5Handler::getWaypoint(const uint16_t &index) const {
    enstein_robot_controller::Waypoint result;
    if(!m_isFileOpen || m_hdf5File == nullptr || !QFile::exists(m_filePath)) {
      qDebug() << "File not open or file does not exist";
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }

    auto jointAngles = getJointValues(index);
    auto plannerValue = getPlannerId(index);
    auto plannerId = [plannerValue](){
      switch(plannerValue.value()) {
        case 0:
          return enstein_robot_controller::PlannerId::PTP;
        case 1:
          return enstein_robot_controller::PlannerId::LIN;
        case 2:
          return enstein_robot_controller::PlannerId::CIRC;
        default:
          return enstein_robot_controller::PlannerId::PTP;
      }
    }();


    auto velocity = getVelocity(index);
    auto acceleration = getAcceleration(index);

    result.index = index;
    result.joint_angles = jointAngles.value();
    result.planner_id = plannerId;
    result.vel_scaling = velocity.value();
    result.acc_scaling = acceleration.value();
    result.comment = getComment(index).value();

    return result;
    
  }

  /***************WAYPOINT GETTERS***************/
  std::expected<uint16_t, FileHandlingError> Hdf5Handler::getGoalCount() const {
    auto result = static_cast<uint16_t>(0);
    if(!m_isFileOpen || m_hdf5File == nullptr || !QFile::exists(m_filePath)) {
      qDebug() << "File not open or file does not exist";
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }

    std::string groupPath = "/user";
    if(H5Lexists(m_hdf5File->getId(), groupPath.c_str(), H5P_DEFAULT) > 0) {

      // Open the user group
      H5::Group userGroup = m_hdf5File->openGroup(groupPath);
      
      // Get the number of objects in the user group
      hsize_t numObjects = userGroup.getNumObjs();
      
      // Count objects that start with "goal_"
      for (hsize_t i = 0; i < numObjects; ++i) {
        std::string objName = userGroup.getObjnameByIdx(i);
        if (objName.starts_with("goal_")) {
          result++;
        }
      }
    } else {
      qDebug() << "User group does not exist";
      return std::unexpected(FileHandlingError::WAYPOINT_NOT_FOUND);
    }
    
    qDebug() << "Found" << result << "waypoints in HDF5 file";
    std::cout << "waypoints found: " << result << '\n';
    return result;
  }

  std::expected<std::array<double, 6>, FileHandlingError> Hdf5Handler::getJointValues(const uint16_t &index) const {
    auto result = std::array<double, 6>{0.0, 0.0, 0.0, 0.0, 0.0, 0.0};
    if(!m_isFileOpen || m_hdf5File == nullptr || !QFile::exists(m_filePath)) {
      qDebug() << "File not open or file does not exist";
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }

    std::string groupPath = "/user/goal_" + std::to_string(index);
    if(H5Lexists(m_hdf5File->getId(), groupPath.c_str(), H5P_DEFAULT) > 0) {
      H5::Group group = m_hdf5File->openGroup(groupPath);
      H5::Attribute jointAnglesAttr = group.openAttribute("joint_angles");
      
      // Get the dataspace to check dimensions
      H5::DataSpace dataSpace = jointAnglesAttr.getSpace();
      
      // Check if it's a 1D array (rank 1)
      int rank = dataSpace.getSimpleExtentNdims();
      if (rank != 1) {
        qDebug() << "Joint angles attribute is not rank 1 (1D array)";
        return std::unexpected(FileHandlingError::INVALID_JOINT_COUNT);
      }
      
      // Get the dimensions
      std::array<hsize_t, 1> dims{0};
      dataSpace.getSimpleExtentDims(dims.data(), nullptr);
      
      // Validate we have exactly 6 joint angles
      constexpr size_t EXPECTED_JOINT_COUNT = 6;
      if (dims[0] != EXPECTED_JOINT_COUNT) {
        qDebug() << "Invalid joint count. Expected:" << EXPECTED_JOINT_COUNT 
                  << "Found:" << dims[0];
        return std::unexpected(FileHandlingError::INVALID_JOINT_COUNT);
      }
      
      // Read the data directly into our array
      jointAnglesAttr.read(H5::PredType::NATIVE_DOUBLE, result.data());
      
      // Debug: Print the joint angles being read
      qDebug() << "Successfully read joint angles for waypoint index:" << index;
      for (size_t i = 0; i < result.size(); ++i) {
        qDebug() << "  Joint" << i << ":" << result[i];
      }
           
    } else {
      qDebug() << "Waypoint does not exist";
      return std::unexpected(FileHandlingError::WAYPOINT_NOT_FOUND);
    }
    return result;
  }

  std::expected<uint8_t, FileHandlingError> Hdf5Handler::getPlannerId(const uint16_t &index) const {
    auto result = static_cast<uint8_t>(0);
    if(!m_isFileOpen || m_hdf5File == nullptr || !QFile::exists(m_filePath)) {
      qDebug() << "File not open or file does not exist";
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }

    std::string groupPath = "/user/goal_" + std::to_string(index);
    if(H5Lexists(m_hdf5File->getId(), groupPath.c_str(), H5P_DEFAULT) > 0) {
      H5::Group group = m_hdf5File->openGroup(groupPath);
      H5::Attribute plannerIdAttr = group.openAttribute("planner_id");
      plannerIdAttr.read(H5::PredType::NATIVE_UINT8, &result);
    } else {
      qDebug() << "Waypoint does not exist";
      return std::unexpected(FileHandlingError::WAYPOINT_NOT_FOUND);
    }
    return result;
  }

  std::expected<double, FileHandlingError> Hdf5Handler::getVelocity(const uint16_t &index) const {
    auto result = 0.0;
    if(!m_isFileOpen || m_hdf5File == nullptr || !QFile::exists(m_filePath)) {
      qDebug() << "File not open or file does not exist";
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }

    std::string groupPath = "/user/goal_" + std::to_string(index);
    if(H5Lexists(m_hdf5File->getId(), groupPath.c_str(), H5P_DEFAULT) > 0) {
      H5::Group group = m_hdf5File->openGroup(groupPath);
      auto velocityAttr = group.openAttribute("vel_scaling");
      velocityAttr.read(H5::PredType::NATIVE_DOUBLE, &result);
    } else {
      qDebug() << "Waypoint does not exist";
      return std::unexpected(FileHandlingError::WAYPOINT_NOT_FOUND);
    }
    return result;
  }

  std::expected<double, FileHandlingError> Hdf5Handler::getAcceleration(const uint16_t &index) const {
    auto result = 0.0;
    if(!m_isFileOpen || m_hdf5File == nullptr || !QFile::exists(m_filePath)) {
      qDebug() << "File not open or file does not exist";
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }

    std::string groupPath = "/user/goal_" + std::to_string(index);
    if(H5Lexists(m_hdf5File->getId(), groupPath.c_str(), H5P_DEFAULT) > 0) {
      H5::Group group = m_hdf5File->openGroup(groupPath);
      H5::Attribute accelerationAttr = group.openAttribute("acc_scaling");
      accelerationAttr.read(H5::PredType::NATIVE_DOUBLE, &result);
    } else {
      qDebug() << "Waypoint does not exist";
      return std::unexpected(FileHandlingError::WAYPOINT_NOT_FOUND);
    }
    return result;
  }

  std::expected<QString, FileHandlingError> Hdf5Handler::getComment(const uint16_t &index) const {
    std::string result;
    if(!m_isFileOpen || m_hdf5File == nullptr || !QFile::exists(m_filePath)) {
      qDebug() << "File not open or file does not exist";
      return std::unexpected(FileHandlingError::FILE_NOT_OPEN);
    }

    std::string groupPath = "/user/goal_" + std::to_string(index);
    if(H5Lexists(m_hdf5File->getId(), groupPath.c_str(), H5P_DEFAULT) > 0) {
      H5::Group group = m_hdf5File->openGroup(groupPath);
      H5::Attribute commentAttr = group.openAttribute("comment");
      commentAttr.read(H5::StrType(H5::PredType::C_S1, MAX_STRING_LENGTH), result);
    }
    return QString::fromStdString(result);
  }

} // namespace enstein_frontend