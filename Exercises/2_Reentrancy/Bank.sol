//SPDX-License-Identifier:MIT
pragma solidity >=0.7.0 <0.9.0;

contract Bank{

    /// @notice Llamada reentrante detectada
    error ReentrantCall();

    /// @notice No se permiten valores nulos (cero) para esta operación
    error ZeroValueNotAllowed();

    /// @notice Falló la transferencia de ETH
    /// @param to Dirección destino
    /// @param amount Monto (wei)
    error TransferFailed(address to, uint256 amount);

    /// @notice Bloqueo para el modificador nonReentrant (2 = unlocked, 1 = locked)
    uint256 private _status = 2;
    
    mapping (address=>uint256) public balance;

    constructor() payable {}

    /// @notice Modificador para prevenir llamadas reentrantes.
    modifier nonReentrant() {
        if (_status != 2) revert ReentrantCall();
        _status = 1;
        _;
        _status = 2;
    }

    function deposit() external payable{
        balance[msg.sender]+=msg.value;
    }

    function retrieve() external nonReentrant {

        uint256 _balance = balance[msg.sender];

        // 1. CHECKS (Verificaciones)
        if (_balance == 0) revert ZeroValueNotAllowed();

        // 2. EFFECTS (Efectos - Actualización de estado)
        balance[msg.sender] = 0;

        // 3. INTERACTIONS (Interacciones - Llamada externa)
        (bool success, ) = msg.sender.call{value: _balance}("");

        if (!success) revert TransferFailed(msg.sender, _balance);
    }

}