import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chamado_provider.dart';
import '../../providers/mensagem_provider.dart';
import '../../models/chamado_model.dart';
import '../../models/user_model.dart';
import '../../core/theme.dart';

class DetalheChamadoScreen extends ConsumerStatefulWidget {
  final String id;
  const DetalheChamadoScreen({super.key, required this.id});

  @override
  ConsumerState<DetalheChamadoScreen> createState() => _DetalheChamadoScreenState();
}

class _DetalheChamadoScreenState extends ConsumerState<DetalheChamadoScreen> {
  final _msgController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Mark as read when entering
    Future.microtask(() {
      ref.read(chamadosProvider.notifier).marcarComoLido(widget.id);
    });
  }

  @override
  void dispose() {
    _msgController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _enviar() async {
    if (_msgController.text.trim().isEmpty) return;
    try {
      await ref.read(mensagensProvider(widget.id).notifier).enviarMensagem(_msgController.text);
      _msgController.clear();
      _scrollToBottom();

      // If tech and chamado is open, reload detail to get updated status
      final user = ref.read(authProvider).user;
      if (user?.tipo == UserType.tecnico) {
        ref.invalidate(chamadoDetalheProvider(widget.id));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _handleResolve() async {
    try {
      await ref.read(chamadosProvider.notifier).alterarStatus(widget.id, 'Resolvido');
      ref.invalidate(chamadoDetalheProvider(widget.id));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final chamadoAsync = ref.watch(chamadoDetalheProvider(widget.id));
    final user = ref.watch(authProvider).user;

    if (user == null) return const SizedBox.shrink();

    return Scaffold(
      body: chamadoAsync.when(
        data: (chamado) => _buildContent(chamado, user),
        loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryBlue)),
        error: (e, _) => Center(
          child: Text('Erro: $e', style: const TextStyle(color: Colors.red)),
        ),
      ),
    );
  }

  Widget _buildContent(ChamadoModel chamado, UserModel user) {
    final isTecnico = user.tipo == UserType.tecnico;
    final canResolve = isTecnico &&
        chamado.status != ChamadoStatus.resolvido &&
        chamado.status != ChamadoStatus.fechado;

    return Column(
      children: [
        // Header
        Container(
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16, right: 16, bottom: 12,
          ),
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue.withOpacity(0.15),
            border: const Border(bottom: BorderSide(color: AppTheme.borderLight)),
          ),
          child: Row(
            children: [
              InkWell(
                onTap: () => context.pop(),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0x1AFFFFFF),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(Icons.arrow_back, color: Colors.white, size: 24),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Chamado #${chamado.id}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      chamado.titulo,
                      style: const TextStyle(fontSize: 13, color: Color(0xFF60A5FA)),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (canResolve) ...[
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _handleResolve,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF059669),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF059669).withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: const Text(
                      'Resolver',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        // Body: Info panel + Chat
        Expanded(
          child: SingleChildScrollView(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Info Card
                _buildInfoCard(chamado, user),
                const SizedBox(height: 20),

                // Chat Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'HISTÓRICO DE CONVERSA',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textMuted,
                        letterSpacing: 1,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF60A5FA).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Chat Ativo',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF60A5FA),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Messages
                _buildChat(widget.id, user),
                const SizedBox(height: 16),
              ],
            ),
          ),
        ),

        // Input area
        _buildInputArea(),
      ],
    );
  }

  Widget _buildInfoCard(ChamadoModel chamado, UserModel user) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0x0DFFFFFF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            chamado.titulo,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              _StatusBadge(status: chamado.status),
              _PriorityBadge(priority: chamado.prioridade),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            height: 1,
            color: const Color(0x0DFFFFFF),
          ),
          const SizedBox(height: 16),

          // Info rows
          _infoRow(Icons.category, 'Categoria', chamado.categoria),
          const SizedBox(height: 12),
          _infoRow(
            Icons.access_time,
            'Aberto em',
            '${DateFormat('dd/MM/yyyy').format(chamado.criadoEm)} às ${DateFormat('HH:mm').format(chamado.criadoEm)}',
          ),
          const SizedBox(height: 12),
          _infoRow(
            Icons.person,
            'Técnico Responsável',
            chamado.tecnicoId != null
                ? (chamado.tecnicoId == user.id ? user.nome : 'Outro Técnico')
                : 'Aguardando Atribuição',
          ),

          const SizedBox(height: 16),
          Container(height: 1, color: const Color(0x0DFFFFFF)),
          const SizedBox(height: 16),

          const Text(
            'DESCRIÇÃO DO PROBLEMA',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppTheme.textMuted,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0x0DFFFFFF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              chamado.descricao,
              style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary, height: 1.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: const Color(0x0DFFFFFF),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 16, color: AppTheme.textSecondary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textMuted,
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                value,
                style: const TextStyle(fontSize: 13, color: Colors.white),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChat(String chamadoId, UserModel user) {
    final mensagensAsync = ref.watch(mensagensProvider(chamadoId));

    return mensagensAsync.when(
      data: (mensagens) {
        if (mensagens.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(20),
            child: const Center(
              child: Text(
                'Nenhuma mensagem ainda. Inicie a conversa!',
                style: TextStyle(color: AppTheme.textMuted),
              ),
            ),
          );
        }

        return Column(
          children: mensagens.map((m) {
            final isMe = m.usuarioId == user.id;
            return Align(
              alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.8,
                ),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isMe ? AppTheme.primaryBlue : const Color(0x1AFFFFFF),
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(20),
                    topRight: const Radius.circular(20),
                    bottomLeft: Radius.circular(isMe ? 20 : 4),
                    bottomRight: Radius.circular(isMe ? 4 : 20),
                  ),
                  border: isMe ? null : Border.all(color: AppTheme.borderLight),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  children: [
                    Text(
                      m.usuario?.nome ?? (isMe ? user.nome : 'Suporte'),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF60A5FA),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      m.mensagem,
                      style: const TextStyle(fontSize: 14, color: Colors.white),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      DateFormat('HH:mm').format(m.criadoEm),
                      style: TextStyle(
                        fontSize: 10,
                        color: isMe ? Colors.white.withOpacity(0.5) : AppTheme.textMuted,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator(color: AppTheme.primaryBlue)),
      error: (e, _) => Text('Erro: $e', style: const TextStyle(color: Colors.red)),
    );
  }

  Widget _buildInputArea() {
    return Container(
      padding: EdgeInsets.only(
        left: 16, right: 16,
        top: 12,
        bottom: MediaQuery.of(context).padding.bottom + 12,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF111827).withOpacity(0.7),
        border: const Border(top: BorderSide(color: AppTheme.borderLight)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: const Color(0x0DFFFFFF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderLight),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgController,
                      style: const TextStyle(color: Colors.white),
                      onSubmitted: (_) => _enviar(),
                      decoration: const InputDecoration(
                        hintText: 'Digite sua mensagem...',
                        hintStyle: TextStyle(color: AppTheme.textMuted),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      ),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Icon(Icons.chat_bubble_outline, color: AppTheme.textMuted, size: 20),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: _enviar,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppTheme.primaryBlue,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryBlue.withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const Icon(Icons.send, color: Colors.white, size: 22),
            ),
          ),
        ],
      ),
    );
  }
}

// Reused badge widgets
class _StatusBadge extends StatelessWidget {
  final ChamadoStatus status;
  const _StatusBadge({required this.status});

  Color get _color {
    switch (status) {
      case ChamadoStatus.aberto: return AppTheme.statusAberto;
      case ChamadoStatus.em_andamento: return AppTheme.statusEmAndamento;
      case ChamadoStatus.aguardando: return AppTheme.statusAguardando;
      case ChamadoStatus.resolvido: return AppTheme.statusResolvido;
      case ChamadoStatus.fechado: return AppTheme.statusFechado;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: _color, borderRadius: BorderRadius.circular(10)),
      child: Text(
        status.label,
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _PriorityBadge extends StatelessWidget {
  final ChamadoPrioridade priority;
  const _PriorityBadge({required this.priority});

  Color get _color {
    switch (priority) {
      case ChamadoPrioridade.baixa: return AppTheme.prioridadeBaixa;
      case ChamadoPrioridade.media: return AppTheme.prioridadeMedia;
      case ChamadoPrioridade.alta: return AppTheme.prioridadeAlta;
      case ChamadoPrioridade.urgente: return AppTheme.prioridadeUrgente;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: _color, borderRadius: BorderRadius.circular(10)),
      child: Text(
        priority.label,
        style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
      ),
    );
  }
}
