# Figurinhas — app iOS sem Mac

## 1. Publicar no GitHub
Esta pasta (`app-ios`) precisa ser a raiz de um repositório, porque o workflow fica em `.github/`.

```powershell
cd Y:\Adobefake\Figurinhas\app-ios
git init
git add .
git commit -m "Figurinhas app"
gh repo create figurinhas-app --private --source . --push
```

## 2. Gerar o .ipa
Ao dar push, o GitHub Actions roda o workflow **Build IPA** (aba Actions). Quando terminar, baixe o artefato **Figurinhas-ipa** — ele contém `Figurinhas.ipa`.

## 3. Instalar no iPhone pelo Windows
1. Instale o **Sideloadly** (sideloadly.io) no Windows e o iTunes/iCloud da Apple (versões de site da Apple, não as da Microsoft Store).
2. Conecte o iPhone por cabo, confie no computador e ative o **Modo Desenvolvedor** (Ajustes > Privacidade e Segurança > Modo Desenvolvedor).
3. No Sideloadly, arraste o `Figurinhas.ipa`, informe seu Apple ID e clique em Start. Digite a senha de app quando pedir.
4. No iPhone: Ajustes > Geral > VPN e Gerenciamento de Dispositivo > confie no seu Apple ID.

O app com Apple ID gratuito expira em **7 dias**. Repita o passo 3 para renovar.

## Observações
- Não testei a compilação nem a importação no WhatsApp. O formato segue o README oficial (pasta `iOS` em github.com/WhatsApp/stickers), mas o nome do tipo do pasteboard (`net.whatsapp.third-party.sticker-pack`) veio da minha memória — confira no README antes de confiar.
- Se o workflow falhar, envie o log para ajustar o código.
