import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../providers/auth_provider.dart';
import '../../providers/chamado_provider.dart';
import '../../models/chamado_model.dart';
import '../../models/user_model.dart';
import '../../core/theme.dart';

class ListaChamadosScreen extends ConsumerStatefulWidget {
  const ListaChamadosScreen({super.key});

  @override
  ConsumerState<ListaChamadosScreen> createState() => _ListaChamadosScreenState();
}

class _ListaChamadosScreenState extends ConsumerState<ListaChamadosScreen> {
  String _activeTab = 'Abertos';
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(chamadosProvider.notifier).fetchChamados());
  }

  List<String> _getTabs(bool isTecnico) {
    if (isTecnico) {
      return ['Abertos', 'Meus Atendimentos', 'Resolvidos', 'Todos'];
    }
    return ['Abertos', 'Em Andamento', 'Resolvidos', 'Todos'];
  }

  List<ChamadoModel> _getFiltered(List<ChamadoModel> chamados, UserModel user) {
    List<ChamadoModel> filtered = [...chamados];

    switch (_activeTab) {
      case 'Abertos':
        filtered = filtered.where((c) => c.status == ChamadoStatus.aberto).toList();
        break;
      case 'Em Andamento':
        filtered = filtered.where((c) => c.status == ChamadoStatus.em_andamento).toList();
        break;
      case 'Meus Atendimentos':
        filtered = filtered.where((c) => c.tecnicoId == user.id).toList();
        break;
      case 'Resolvidos':
        filtered = filtered.where((c) =>
            c.status == ChamadoStatus.resolvido || c.status == ChamadoStatus.fechado).toList();
        break;
    }

    if (_searchQuery.trim().isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      filtered = filtered.where((c) {
        final date = DateFormat('dd/MM/yyyy').format(c.criadoEm);
        return c.titulo.toLowerCase().contains(query) ||
            c.id.toString().contains(query) ||
            c.descricao.toLowerCase().contains(query) ||
            date.contains(query);
      }).toList();
    }

    return filtered;
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authProvider).user;
    final state = ref.watch(chamadosProvider);
    if (user == null) return const SizedBox.shrink();

    final isTecnico = user.tipo == UserType.tecnico;
    final tabs = _getTabs(isTecnico);
    final filtered = _getFiltered(state.chamados, user);

    return Scaffold(
      body: Column(
        children: [
          // Header
          Container(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 16,
              left: 20, right: 20, bottom: 16,
            ),
            decoration: BoxDecoration(
              color: AppTheme.primaryBlue.withOpacity(0.15),
              border: const Border(bottom: BorderSide(color: AppTheme.borderLight)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        isTecnico ? 'Painel do Técnico' : 'Meus Chamados',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Tabs
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: tabs.map((tab) {
                      final isActive = _activeTab == tab;
                      return Padding(
                        padding: const EdgeInsets.only(right: 12),
                        child: GestureDetector(
                          onTap: () => setState(() => _activeTab = tab),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: isActive ? AppTheme.primaryBlue : Colors.transparent,
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: isActive
                                  ? [BoxShadow(
                                      color: AppTheme.primaryBlue.withOpacity(0.3),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    )]
                                  : null,
                            ),
                            child: Text(
                              tab,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isActive ? Colors.white : AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 12),

                // Search
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0x0DFFFFFF),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppTheme.borderLight),
                  ),
                  child: TextField(
                    style: const TextStyle(color: Colors.white),
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: const InputDecoration(
                      hintText: 'Pesquisar por título, ID ou descrição...',
                      hintStyle: TextStyle(color: AppTheme.textMuted),
                      prefixIcon: Icon(Icons.search, color: AppTheme.textMuted, size: 20),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Content
          Expanded(
            child: state.isLoading && state.chamados.isEmpty
                ? const Center(
                    child: CircularProgressIndicator(color: AppTheme.primaryBlue),
                  )
                : filtered.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: const Color(0x0DFFFFFF),
                                borderRadius: BorderRadius.circular(40),
                              ),
                              child: const Icon(Icons.list_alt, size: 40, color: Color(0x33FFFFFF)),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'Nenhum chamado encontrado nesta categoria.',
                              style: TextStyle(color: AppTheme.textMuted, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => ref.read(chamadosProvider.notifier).fetchChamados(),
                        color: AppTheme.primaryBlue,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: filtered.length,
                          itemBuilder: (context, index) {
                            return _ChamadoCard(
                              chamado: filtered[index],
                              currentUserId: user.id,
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: !isTecnico
          ? Container(
              margin: const EdgeInsets.only(bottom: 0),
              child: FloatingActionButton(
                onPressed: () => context.push('/chamados/novo'),
                backgroundColor: AppTheme.primaryBlue,
                elevation: 12,
                child: const Icon(Icons.add, size: 32, color: Colors.white),
              ),
            )
          : null,
    );
  }
}

class _ChamadoCard extends StatelessWidget {
  final ChamadoModel chamado;
  final int currentUserId;

  const _ChamadoCard({required this.chamado, required this.currentUserId});

  @override
  Widget build(BuildContext context) {
    final unread = chamado.unreadCount(currentUserId);

    return GestureDetector(
      onTap: () => context.push('/chamados/${chamado.id}'),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0x0DFFFFFF),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.borderLight),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top row: ID + chevron
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF60A5FA).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '#${chamado.id}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontFamily: 'monospace',
                      color: Color(0xFF60A5FA),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppTheme.textMuted, size: 20),
              ],
            ),
            const SizedBox(height: 12),

            // Title
            Text(
              chamado.titulo,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),

            // Badges
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                _StatusBadge(status: chamado.status),
                _PriorityBadge(priority: chamado.prioridade),
                if (unread > 0)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    constraints: const BoxConstraints(minWidth: 18),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$unread',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
              ],
            ),

            // Bottom row: date + status
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.only(top: 12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Color(0x0DFFFFFF))),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.access_time, size: 12, color: AppTheme.textMuted),
                      const SizedBox(width: 6),
                      Text(
                        '${DateFormat('dd/MM/yyyy').format(chamado.criadoEm)} ${DateFormat('HH:mm').format(chamado.criadoEm)}',
                        style: const TextStyle(fontSize: 11, color: AppTheme.textMuted),
                      ),
                    ],
                  ),
                  Text(
                    chamado.tecnicoId != null
                        ? (chamado.tecnicoId == currentUserId ? 'Com você' : 'Assumido')
                        : 'Aguardando',
                    style: const TextStyle(fontSize: 11, color: AppTheme.textMuted, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        status.label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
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
      decoration: BoxDecoration(
        color: _color,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        priority.label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
