#include "frontend/serial_handler.hpp"
#include <qcontainerfwd.h>
#include <qlist.h>
#include <qserialport.h>
#include <expected>
#include <memory>

namespace enstein_frontend {
  EnsteinSerialHandler::EnsteinSerialHandler()
  : m_isConnected(false),
    m_baudRate(BAUDRATE),
    m_port(std::make_unique<QSerialPort>(nullptr))
    {
      setPortInfo();
    };
  EnsteinSerialHandler::~EnsteinSerialHandler(){
    if(m_port->isOpen()){
      m_port->close();
    }
  }

  std::expected<bool, QString> EnsteinSerialHandler::connectPort(){
    // Set port initially
    m_port->setPort(m_portInfo);

    auto baudRes = m_port->setBaudRate(QSerialPort::Baud115200);
    if(!baudRes) {return std::unexpected<QString>("Error Setting Baud Rate");}

    auto parityRes = m_port->setParity(QSerialPort::NoParity);
    if(!parityRes) {return std::unexpected<QString>("Error Setting Parity");}

    auto dataBitRes = m_port->setDataBits(QSerialPort::Data8);
    if(!dataBitRes) {return std::unexpected<QString>("Error Setting Data Bits");}

    auto flowRes = m_port->setFlowControl(QSerialPort::NoFlowControl);
    if(!flowRes) {return std::unexpected<QString>("Error Setting Flow Rate");}

    auto stopBitRes = m_port->setStopBits(QSerialPort::OneStop);
    if(!stopBitRes) {return std::unexpected<QString>("Error Setting Stop Bit");}

    m_port->open(QIODevice::ReadWrite);
    if(!m_port->isOpen()){
      return std::unexpected<QString>("Error Opening Port");
    }

    return true;
  }

  bool EnsteinSerialHandler::getisConnected() const{
    return m_isConnected;
  }

  void EnsteinSerialHandler::setPortInfo(){
    auto ports = QSerialPortInfo::availablePorts();
    for (const auto &port : ports){
      const auto& portname = port.portName();
      if(portname.contains("ttyACM") || portname.contains("ttyUSB")){
        m_portInfo = port;
        m_portName = portname;
      }
    }
  }

  bool EnsteinSerialHandler::checkSerialConnection(){
    const QString data{"EnsteinIO"};
    m_port->write(data.toUtf8() + '\n');

    if(m_port->waitForBytesWritten()){
      if (m_port->waitForReadyRead(100)) {
        auto readByte = m_port->readAll();
        if(readByte.contains("isvalid")){
          return true;
        }
      }
    }
    return false;
  }
}