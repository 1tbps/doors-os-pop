# cosmic-greeter do Doors

A tela de login (e a de bloqueio) do COSMIC (github.com/pop-os/cosmic-greeter) com duas mudanças do
Doors:

- `fundo.png`: o fundo de reserva, embutido no programa (`res/background.png`, `include_bytes!`), que
  a tela de login mostra enquanto o usuário ainda não tem papel de parede registrado pelo cosmic-bg
  (no primeiro boot, antes do primeiro login). O do Pop é a arte do Pop (órbitas e foguete); o do
  Doors é a ilha flutuante, o papel de parede padrão (`DoorsIlhaflutuante/.../2560x1440.jpg` do
  doors-componentes, convertido para PNG). Depois do primeiro login a tela de login já mostra o
  papel de parede do usuário, com ou sem esta mudança.
- `doors.patch`: o pedido de senha no campo traduzido ("Password:" → "Senha:", chave
  `doors-password-prompt` no i18n). O texto vem do PAM, pelo greetd, e o greetd não chama
  `setlocale`: o PAM responde sempre em inglês, mesmo com a tradução (Linux-PAM.mo) instalada. Só
  o texto mostrado é traduzido; o pedido original segue como veio.

O pacote fica no sistema instalado (não só no pendrive, como o instalador). Quando o Pop publica um
cosmic-greeter mais novo, o apt troca o do Doors pelo dele, até o Doors republicar: de propósito,
sem fixar a versão, para não segurar as correções do Pop na tela de login.

Publicar: aba Actions > Publicar cosmic-greeter > Run workflow. Ele lê a versão do cosmic-greeter no
repositório do Pop, compila o mesmo commit com as mudanças e publica `<versão do Pop>+doors<N>` no
APT do Doors. A cada mudança aqui, suba o `DOORS_REV` do `fonte.env`.
