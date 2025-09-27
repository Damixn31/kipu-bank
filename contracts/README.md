# KipuBank - Contrato Inteligente de Bóveda de ETH

**KipuBank** es un contrato inteligente en Solidity que permite a los usuarios depositar y retirar tokens nativos de Ethereum (ETH) de manera segura en una bóveda personal.

características:  
- Los usuarios pueden depositar ETH en su bóveda individual.  
- Los usuarios pueden retirar fondos, pero solo hasta un límite máximo por transacción (`withdrawLimit`).  
- Existe un límite global de depósitos (`bankCap`) para el contrato.  
- Se emiten eventos en cada depósito y retiro exitoso.  
- Se mantiene un registro del número de depósitos y retiros realizados.  
- Se implementan buenas prácticas de seguridad:  
  - Uso de errores personalizados.  
  - Patrón **checks-effects-interactions**.  
  - Modificador para validar montos.  
  - Transferencias de ETH seguras con fallback.  
- Funciones públicas, privadas y de vista para control y consulta de balances.

---

## Instrucciones de despliegue
- En Remix:  
1. Selecciona `Deploy & Run Transactions`.  
2. Haz clic en **Deploy**.  
3. Necesitas dos parámetros:  
- `_withdrawLimit`: límite máximo de retiro por transacción en wei.  
- `_bankCap`: límite total de depósitos en wei.  

## Cómo interactuar con el contrato
Una vez desplegado, podes interactuar con las funciones del contrato:

### Funciones de depósito y retiro

- **deposit()**  
  - Tipo: `external payable`  
  - Permite depositar ETH en la bóveda personal.  
  - Ejemplo en Remix:  
    1. Selecciona la función `deposit`.  
    2. Ingresa la cantidad de ETH en el campo **Value**.  
    3. Haz clic en **Transact**.  

- **withdraw(_amount)**  
  - Tipo: `external`  
  - Permite retirar ETH hasta el límite por transacción.  
  - Parámetro: `_amount` en wei.  

### Funciones de consulta

- **getMyBalance()**  
  - Tipo: `external view`  
  - Retorna el balance del usuario que llama la función.

- **getUserBalance(_user)**  
  - Tipo: `external view`  
  - Retorna el balance de otro usuario.  
  - Parámetro: `_user` → dirección Ethereum.

### Eventos

- **Deposit(address user, uint256 amount, uint256 newBalance)**  
  - Emitido al depositar ETH exitosamente.

- **Withdrawal(address user, uint256 amount, uint256 newBalance)**  
  - Emitido al retirar ETH exitosamente.

---

## Seguridad

- El contrato utiliza **ReentrancyGuard** para prevenir ataques de reentrada.  
- Todas las funciones que transfieren ETH siguen el patrón **checks-effects-interactions**.  
- Se utilizan **errores personalizados** en lugar de mensajes de `require`.  
- El contrato es compatible con contratos externos que puedan recibir ETH mediante `.call{value: ...}`.  

---

## Notas adicionales

- Asegúrate de probar el contrato en **testnet** antes de usar en mainnet.  
- Los límites (`withdrawLimit` y `bankCap`) se establecen al desplegar y no pueden modificarse después.  
- Las funciones de consulta (`getMyBalance` y `getUserBalance`) no consumen gas.

## Dirección del contrato desplegado
[Contrato](https://eth-sepolia.blockscout.com/address/0x0922C9e005d283eb8185666EE2C20bF215bfdE55?tab=contract)
