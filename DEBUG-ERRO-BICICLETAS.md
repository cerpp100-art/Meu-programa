# 🔧 DEBUG: Erro ao Cadastrar Bicicletas

**Data:** 06/02/2026

---

## 🐛 PROBLEMA RELATADO

Ao tentar cadastrar apenas uma bicicleta (sem carros, sem vagas), o sistema apresenta erro:
```
"Erro ao salvar veículo"
```

---

## ✅ CORREÇÕES IMPLEMENTADAS

### **1. Coleta de Fotos com Preview**

**Problema:**
- Quando o input não tinha arquivo novo, estava colocando `null`
- Não preservava fotos existentes ao editar
- Não verificava se havia preview carregado

**Solução:**
```javascript
// ANTES
for (const input of bicicletasInputs) {
    if (input.files && input.files[0]) {
        const base64 = await this.readFileAsBase64(input.files[0]);
        bicicletasFotos.push(base64);
    } else {
        bicicletasFotos.push(null);
    }
}

// AGORA
for (let i = 0; i < bicicletasInputs.length; i++) {
    const input = bicicletasInputs[i];
    if (input.files && input.files[0]) {
        // Nova foto foi selecionada
        const base64 = await this.readFileAsBase64(input.files[0]);
        bicicletasFotos.push(base64);
    } else {
        // Verificar se há foto no preview (edição)
        const previewContainer = document.querySelector(`.bicicletas-preview-${i}`);
        if (previewContainer) {
            const img = previewContainer.querySelector('img');
            if (img) {
                // Foto existente no preview
                bicicletasFotos.push(img.src);
            } else {
                bicicletasFotos.push(null);
            }
        } else {
            bicicletasFotos.push(null);
        }
    }
}
```

### **2. Mensagens de Erro Detalhadas**

**Adicionado:**
```javascript
console.log('Dados para salvar:', dados);

try {
    // ... código de salvamento
} catch (error) {
    console.error('Erro ao salvar veículo:', error);
    console.error('Stack:', error.stack);
    showToast('Erro ao salvar veículo: ' + error.message, 'error');
}
```

---

## 🧪 COMO TESTAR

### **Passo 1: Abrir Console do Navegador**

1. Pressione **F12** no navegador
2. Vá para a aba **Console**
3. Deixe o console aberto

### **Passo 2: Tentar Cadastrar Bicicleta**

1. Clique em "Cadastrar Veículo"
2. Preencha:
   ```
   Apartamento: 201
   Quantidade de Vagas: 0
   Bicicletas: 2
   ```
3. Clique em "📷 Foto" para cada bicicleta
4. Selecione uma imagem
5. Clique em "Salvar"

### **Passo 3: Verificar Console**

Procure por:

1. **Mensagem de log:**
   ```
   Dados para salvar: {
     apartamento: "201",
     qtd_vagas: 0,
     vagas: [],
     veiculos_lista: [],
     bicicletas: 2,
     bicicletas_fotos: [base64..., base64...],
     ...
   }
   ```

2. **Se houver erro:**
   ```
   Erro ao salvar veículo: [mensagem do erro]
   Stack: [stack trace completo]
   ```

### **Passo 4: Reportar Erro**

Se o erro persistir, copie e cole:
1. A mensagem de erro completa
2. O stack trace
3. O objeto "Dados para salvar"

---

## 🔍 POSSÍVEIS CAUSAS

### **Causa 1: Tamanho da Imagem**

**Problema:** Imagem muito grande (Base64) pode exceder limite do IndexedDB

**Solução:**
- Redimensionar imagem antes do upload
- Limitar tamanho máximo da imagem

**Como verificar:**
```javascript
// No console, após selecionar foto:
const input = document.querySelector('.bicicletas-foto');
const file = input.files[0];
console.log('Tamanho do arquivo:', file.size, 'bytes');
console.log('Tamanho em MB:', (file.size / 1024 / 1024).toFixed(2));
```

**Limite seguro:** ~5MB por imagem

---

### **Causa 2: Erro no IndexedDB**

**Problema:** IndexedDB não inicializado ou corrompido

**Solução:**
```javascript
// No console do navegador:
// 1. Verificar se DB está inicializado
console.log('DB inicializado:', db);

// 2. Verificar object stores
console.log('Object stores:', Array.from(db.objectStoreNames));

// 3. Resetar banco (SE NECESSÁRIO - apaga tudo!)
indexedDB.deleteDatabase('GestaoCondominialDB');
// Depois recarregar a página
```

---

### **Causa 3: Formato de Dados Inválido**

**Problema:** Algum campo com formato incorreto

**Verificar no console:**
```javascript
// Dados para salvar devem ter:
{
  apartamento: string,          // ✅ "201"
  qtd_vagas: number,           // ✅ 0
  vagas: array,                // ✅ []
  veiculos_lista: array,       // ✅ []
  bicicletas: number,          // ✅ 2
  bicicletas_fotos: array,     // ✅ [base64, base64]
  moto_eletrica: number,       // ✅ 0
  moto_eletrica_fotos: array,  // ✅ []
  moto_combustao: number,      // ✅ 0
  moto_combustao_fotos: array, // ✅ []
  data_cadastro: string        // ✅ "2026-02-06T..."
}
```

---

### **Causa 4: Validação Bloqueando**

**Problema:** Validação não permitindo salvar

**Verificar:**
```javascript
// No console, antes de clicar em Salvar:
const qtdVagas = parseInt(document.getElementById('veiculo-qtd-vagas').value) || 0;
const bicicletas = parseInt(document.getElementById('veiculo-bicicletas').value) || 0;
const motoEletrica = parseInt(document.getElementById('veiculo-moto-eletrica').value) || 0;
const motoCombustao = parseInt(document.getElementById('veiculo-moto-combustao').value) || 0;

const veiculosItems = document.querySelectorAll('.veiculo-item');
const temVeiculos = veiculosItems.length > 0;
const temBicicletasOuMotos = bicicletas > 0 || motoEletrica > 0 || motoCombustao > 0;
const temVagas = qtdVagas > 0;

console.log('Validação:', {
    qtdVagas,
    bicicletas,
    motoEletrica,
    motoCombustao,
    temVeiculos,
    temBicicletasOuMotos,
    temVagas,
    passaValidacao: temVeiculos || temBicicletasOuMotos || temVagas
});
```

**Deve mostrar:**
```
Validação: {
    qtdVagas: 0,
    bicicletas: 2,
    motoEletrica: 0,
    motoCombustao: 0,
    temVeiculos: false,
    temBicicletasOuMotos: true,  ✅
    temVagas: false,
    passaValidacao: true         ✅
}
```

---

## 🔧 TESTES ALTERNATIVOS

### **Teste 1: Cadastrar SEM Fotos**

Tente cadastrar apenas bicicletas SEM anexar fotos:
```
Apartamento: 201
Quantidade de Vagas: 0
Bicicletas: 2
(NÃO anexar fotos)
```

**Se funcionar:** O problema está na foto (tamanho ou formato)  
**Se não funcionar:** O problema está na estrutura de dados

---

### **Teste 2: Cadastrar COM Vagas**

Tente adicionar pelo menos uma vaga:
```
Apartamento: 201
Quantidade de Vagas: 1
  - Adicionar Vaga (Subsolo, Própria)
Bicicletas: 2
  - Anexar fotos
```

**Se funcionar:** Problema específico com qtd_vagas = 0  
**Se não funcionar:** Problema mais geral

---

### **Teste 3: Cadastrar Moto ao Invés de Bicicleta**

Tente com moto:
```
Apartamento: 201
Quantidade de Vagas: 0
Bicicletas: 0
Moto Elétrica: 1
  - Anexar foto
```

**Se funcionar:** Problema específico com bicicletas  
**Se não funcionar:** Problema geral com bicicletas/motos

---

## 📝 CHECKLIST DE DEBUG

- [ ] Console do navegador aberto (F12)
- [ ] Tentou cadastrar bicicleta
- [ ] Verificou mensagem de erro no console
- [ ] Verificou objeto "Dados para salvar"
- [ ] Testou sem fotos
- [ ] Testou com vagas
- [ ] Testou com moto ao invés de bicicleta
- [ ] Verificou tamanho da imagem
- [ ] Verificou se IndexedDB está funcionando
- [ ] Copiou mensagem de erro completa

---

## 🆘 SE NADA FUNCIONAR

### **Opção 1: Resetar IndexedDB**

```javascript
// No console do navegador:
indexedDB.deleteDatabase('GestaoCondominialDB');
```

**Depois:**
1. Recarregar página (F5)
2. Tentar cadastrar novamente

**⚠️ ATENÇÃO:** Isso apaga todos os dados!

---

### **Opção 2: Usar Navegador Diferente**

Tente em outro navegador:
- Chrome
- Firefox
- Edge

Se funcionar em outro navegador: Problema no navegador atual

---

### **Opção 3: Limpar Cache**

1. Pressione Ctrl + Shift + Delete
2. Selecione:
   - [x] Cache
   - [x] Cookies
   - [x] Dados de site
3. Limpar dados
4. Recarregar página

---

## 📊 RELATÓRIO DE ERRO ESPERADO

Se o erro persistir, forneça:

```
1. Mensagem de erro:
   [copiar do console]

2. Stack trace:
   [copiar do console]

3. Dados para salvar:
   [copiar do console]

4. Tamanho da foto:
   [copiar do console]

5. Navegador e versão:
   [Chrome 120, Firefox 115, etc.]

6. Testes realizados:
   - [ ] Sem fotos
   - [ ] Com vagas
   - [ ] Com moto
   - [ ] Outro navegador
```

---

## ✅ PRÓXIMOS PASSOS

Baseado no erro específico que aparecer no console, podemos:

1. **Ajustar validação** se for problema de validação
2. **Otimizar fotos** se for problema de tamanho
3. **Corrigir estrutura** se for problema de dados
4. **Resetar DB** se for problema de corrupção

---

**Por favor, execute os testes acima e reporte os resultados do console!**
