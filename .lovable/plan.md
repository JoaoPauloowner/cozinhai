# FilaPronta — atendimento, cardápio e fila para food service

## Objetivo

Criar uma plataforma em português para várias pizzarias e lanchonetes, cada uma com sua conta, cardápio, WhatsApp, pedidos e fila. A primeira versão terá um sistema próprio de pedidos; a integração com PDVs externos ficará preparada para uma etapa seguinte, sem simular uma integração real agora.

## Experiência do cliente

- **Cardápio digital público e responsivo** por estabelecimento, com categorias, fotos, preços, disponibilidade, adicionais, observações, carrinho e pedidos para retirada ou entrega.
- **Pedido sem cadastro**, coletando somente os dados necessários e gerando um código e um link público seguro de acompanhamento.
- **Acompanhamento em tempo real**, com etapa atual, posição na fila e faixa estimada de espera, atualizados quando a equipe movimenta o pedido.
- **Atendimento pelo WhatsApp**, capaz de apresentar o cardápio, tirar dúvidas, montar e confirmar pedidos automaticamente, informar preços reais, estimar espera e consultar andamento.

## Operação do estabelecimento

- **Painel principal** com pedidos de hoje, tempo médio, fila ativa, vendas e alertas de atraso.
- **Tela de cozinha e pedidos** em colunas: recebido, confirmado, em preparo, pronto, saiu para entrega e concluído; detalhes, observações e histórico de mudanças.
- **Central de atendimento** com conversas do WhatsApp, pedido associado, resposta manual e transferência do agente para uma pessoa.
- **Editor de cardápio** para categorias, itens, preços, fotos, adicionais, horários e disponibilidade.
- **Configurações da operação**, incluindo capacidade simultânea da cozinha, tempos de preparo, tempo de entrega, horários e mensagens automáticas.
- **Perfis de acesso** para proprietário, atendente e cozinha, com cada usuário vendo apenas os estabelecimentos aos quais pertence.

## Agente de atendimento

- Usar o histórico completo da conversa e ferramentas ligadas aos dados reais do estabelecimento; o agente não poderá inventar item, preço, disponibilidade ou prazo.
- Confirmar automaticamente somente pedidos com itens, quantidades, modalidade, dados do cliente e endereço válidos.
- Transferir para atendente quando houver dúvida ambígua, problema, pedido especial fora das regras ou solicitação do cliente.
- Enviar atualizações de confirmação, preparo, saída e conclusão pelo WhatsApp; mensagens fora da janela de atendimento usarão templates aprovados pela Meta.
- Registrar mensagens, respostas, entregas e falhas para auditoria e recuperação, evitando pedidos ou respostas duplicados.

## Fila e estimativa de espera

- Calcular uma faixa de espera a partir do tempo dos itens, carga dos pedidos ativos, capacidade da cozinha e, quando houver, tempo de entrega.
- Recalcular quando um pedido entra, avança, atrasa ou é cancelado, mostrando ao cliente que a estimativa pode mudar.
- Permitir ajuste manual pela equipe, mantendo o motivo no histórico.
- Criar regras testadas para cálculo, posição na fila, transições de etapa e permissões de cada perfil.

## Identidade visual

Adotar o nome de trabalho **FilaPronta** e uma direção inspirada em uma cozinha profissional: tons quentes de creme, tomate e manjericão, tipografia marcante, cartões de pedidos muito legíveis e uma tela de cozinha eficiente tanto no computador quanto no tablet. O cardápio terá apresentação mais visual e apetitosa, sem aparência de painel administrativo genérico.

## Etapas de implementação

1. Ativar o Lovable Cloud e criar autenticação, estabelecimentos, membros, cardápios, clientes, conversas, pedidos, fila e histórico com isolamento entre negócios.
2. Substituir a página inicial provisória, criar a apresentação do produto, o acesso e toda a área operacional protegida.
3. Construir o cardápio público, o carrinho, a criação do pedido e o acompanhamento pelo código.
4. Implementar a fila, as estimativas, a cozinha, os indicadores e os dados de exemplo de uma pizzaria e uma lanchonete.
5. Conectar o WhatsApp Business, criar o receptor assinado de mensagens e o armazenamento durável de eventos antes de ativar envios e respostas.
6. Integrar o agente pela Lovable AI, conectando suas ações ao cardápio, aos pedidos e à fila.
7. Testar regras e o fluxo completo: cliente faz pedido, equipe movimenta a fila e o cliente vê a atualização. Validar também o WhatsApp após a conexão da conta; aprovação de templates e recebimento externo dependem da Meta e da publicação do app.

## Detalhes técnicos

- TanStack Start, React e Tailwind CSS, com rotas públicas para cardápio e acompanhamento e rotas autenticadas para operação.
- Lovable Cloud para banco, autenticação, arquivos e isolamento por estabelecimento com permissões rigorosas.
- Funções de servidor para ações internas; `POST /api/public/whatsapp/webhook` para receber mensagens e status com verificação de assinatura.
- Lovable AI Gateway para o agente, com saída estruturada e ferramentas de consulta e alteração devidamente validadas.
- Conector oficial do WhatsApp Business; nenhuma credencial no navegador.
- Metadados próprios por página e testes automatizados das regras de negócio e do roteamento.

## Fora desta primeira versão

- Integração real com um PDV externo, que exigirá saber qual sistema será usado e quais APIs ele oferece.
- Cobrança online no cardápio; inicialmente, o pedido será registrado para pagamento conforme as formas aceitas pelo estabelecimento.
