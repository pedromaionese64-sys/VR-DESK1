# VR Desk (.ipa)

App nativo que embute o VR Desk (pasta `www`) e libera a câmera.
O GitHub compila o .ipa na nuvem. Instale pelo SideStore ou LiveContainer.

1. No PC, extraia o zip (botão direito → Extrair tudo).
2. Crie um repositório no GitHub (público = grátis) e envie TODO o conteúdo
   da pasta extraída (inclui `.github`, `App`, `www`, `project.yml`).
   Se a pasta `.github` não subir pelo navegador, use git:

       git init && git add . && git commit -m "vr desk"
       git branch -M main
       git remote add origin https://github.com/SEU_USUARIO/SEU_REPO.git
       git push -u origin main

3. Aba **Actions** → **Build IPA** → **Run workflow** (leva alguns minutos).
4. Baixe o artefato **VRDesk-ipa**, extraia o .zip e instale o `VRDesk.ipa`
   pelo SideStore ("+") ou LiveContainer.
5. Abra o app em paisagem, toque em **Iniciar VR** e permita a câmera.

Se o build falhar, copie o erro do passo em vermelho em Actions.
