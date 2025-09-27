// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

/* @title KipuBank 
 * @author Damixn31
 * @notice Los usuarios pueden depositar ETH en su bóveda perosonal, 
 * retirar con límite fijo por transacción, y el banco
 * tiene tope global de dépositos.
 * @dev Incluye protección contra reentrancy y registro de eventos
 */
contract KipuBank is ReentrancyGuard {
  /////////////////////////////////////////////////////////////////////////
  //                            VARIABLES                                //
  /////////////////////////////////////////////////////////////////////////
  // @notice Limite máximo de retiro por transacción (en wei)
  uint256 public immutable withdrawLimit;
    // @notice Límite global de depósitos (en wei)
  uint256 public immutable bankCap;
  // @notice Depósito mínimo permitido 
  uint256 public constant MIN_DEPOSIT = 0.001 ether;
  // @notice Total acumulado de depósitos en el contrato
  uint256 public totalDeposits;
  /// @notice Total acumulado de retiros en el contrato
  uint256 public totalWithdrawals;
  // @notice Contador de operaciones de depósito exitoso
  uint256 public depositsCount;
  // @notice Contador de operaciones de retiro exitoso
  uint256 public withdrawalsCount;
  
  
  // @notice Mapeo de los balances individuales  de los usuarios
  mapping(address => uint256) private userBalances;

  /////////////////////////////////////////////////////////////////////////
  //                            ERRORES                                  //
  /////////////////////////////////////////////////////////////////////////
  // @notice Error al superar el límite global de depósitos
  error DepositExceedsBankCap(uint256 attempted, uint256 remainingCap);
  // @notice Error al superar el límite máximo de retiro
  error WithdrawExceedsLimit(uint256 attempted, uint256 limit);
  // @notice Error al retirar más de lo que se tiene
  error WithdrawExceedsBalance(uint256 attempted, uint256 balance);
  // @notice Error al intentar un monto menor al mínimo permitido
  error AmountTooSmall(uint256 attempted, uint minimum);
  // @notice Error en transferencia de ETH
  error TransferFailed();
  /////////////////////////////////////////////////////////////////////////
  //                            EVENTOS                                  //
  /////////////////////////////////////////////////////////////////////////
  // @notice Evento emitido cuando alguien deposita
  event Deposit(address indexed user, uint256 amount, uint256 newBalance);
  // @notice Evento emitido cuando alguien retira
  event Withdrawal(address indexed user, uint256 amount, uint256 newBalance);
  /////////////////////////////////////////////////////////////////////////
  //                            MODIFICADOR                              //
  /////////////////////////////////////////////////////////////////////////
  // @notice Valida que el monto sea mayor que cero y mayor al mínimo
  modifier positiveAmount(uint256 _amount) {
    if (_amount < MIN_DEPOSIT) revert AmountTooSmall(_amount, MIN_DEPOSIT);
    _;
  }
  /////////////////////////////////////////////////////////////////////////
  //                            CONSTRUCTOR                              //
  /////////////////////////////////////////////////////////////////////////
  // @param _withdrawLimit Limite máximo de retiro por transacción (en wei)
  // @param _bankCap Límite global de depósitos (wei)
  constructor(uint256 _withdrawLimit, uint256 _bankCap) {
    if (_withdrawLimit == 0) revert AmountTooSmall(0, MIN_DEPOSIT);
    if (_bankCap == 0) revert AmountTooSmall(0, MIN_DEPOSIT);

    withdrawLimit = _withdrawLimit;
    bankCap = _bankCap;
  }
  /////////////////////////////////////////////////////////////////////////
  //                            FUNCIONES PRIVADAS                       //
  /////////////////////////////////////////////////////////////////////////
  // @notice Aumenta el balance de un usuario
  // @param _user Dirección del usuario
  // @param _amount Monto a sumar
  function _increaseBalance(address _user, uint256 _amount) private {
    userBalances[_user] += _amount;
  }
  /////////////////////////////////////////////////////////////////////////
  //                            FUNCIONES EXTERNAS                       //
  /////////////////////////////////////////////////////////////////////////
  // @notice Depositar ETH en tu bóveda personal
  function deposit() external payable positiveAmount(msg.value) nonReentrant {
    if (totalDeposits + msg.value > bankCap) {
      revert DepositExceedsBankCap(msg.value, bankCap - totalDeposits);
    }

    _increaseBalance(msg.sender, msg.value);
    totalDeposits += msg.value;
    depositsCount += 1;

    emit Deposit(msg.sender, msg.value, userBalances[msg.sender]);
  }

  // @notice Retirar un monto específico de tu saldo
  // @param _amount Cantidad a retirar (en wei)
  function withdraw(uint256 _amount) external positiveAmount(_amount) nonReentrant {
    if (_amount > withdrawLimit) {
      revert WithdrawExceedsLimit(_amount, withdrawLimit);
    }

    if (_amount > userBalances[msg.sender]) {
      revert WithdrawExceedsBalance(_amount, userBalances[msg.sender]);
    }
  
    // Efecto antes de la interacción
    userBalances[msg.sender] -= _amount;
    totalWithdrawals += _amount;
    withdrawalsCount += 1;

    emit Withdrawal(msg.sender, _amount, userBalances[msg.sender]);

   // interacción transferencia segura
    (bool success, ) = payable(msg.sender).call{value: _amount}("");
    if (!success) revert TransferFailed();
  }

  // @notice Consultar el balance del contrato (todos los ETH guardado)
  function getMyBalance() external view returns (uint256) {
    return userBalances[msg.sender];
  }
  // @notice Consultar un saldo de un usuario
  // @param _user Dirección del usuario
  function getUserBalance(address _user) external view returns (uint256) {
    return userBalances[_user];
  }
  // @dev Prevenir  que alguien mande ETH directo sin pasar por deposit()
  receive() external payable {
    revert("Usa deposit() para enviar ETH");
  }
}
