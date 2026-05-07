<%@ Page Language="C#" AutoEventWireup="true" CodeFile="index.cs" Inherits="index" %>
<%--
    index.aspx — Page ENFANT compatible SPA (Dashboard)
    ⚠️ IMPORTANT : Cette page ne doit PAS contenir de structure HTML complète !
    Elle fournit UNIQUEMENT les fragments pour injection dans shell.aspx
--%>

<%-- CSS spécifique à cette page --%>
<link rel="stylesheet" href="css/style.css?v=<%=AuthHelper.Version %>" data-spa-page="dashboard">

<%-- META SPA pour titre et breadcrumb --%>
<meta name="spa-title" content="Tableau de bord">
<meta name="spa-breadcrumb" content="Dashboard">

<%-- ═══════════════════════════════════════════════════════════════════════
     FRAGMENT PRINCIPAL — injecté dans #spa-content du shell
═══════════════════════════════════════════════════════════════════════ --%>
<div id="spa-fragment">
    <section class="content">
        <div class="container-fluid">

            <!-- KPI Row -->
            <div class="kpi-row">
                <div class="kpi-card" onclick="showKPIDetail('eleves')">
                    <div class="kpi-accent" style="background:var(--primary)"></div>
                    <div class="kpi-label">Total élèves</div>
                    <div class="kpi-val" id="valEleves">—</div>
                    <div class="kpi-sub"><span class="pill pill-up" id="pillEleves">+0</span><span>depuis la rentrée</span></div>
                </div>
                <div class="kpi-card" onclick="showKPIDetail('classes')">
                    <div class="kpi-accent" style="background:var(--success)"></div>
                    <div class="kpi-label">Classes actives</div>
                    <div class="kpi-val" id="valClasses">—</div>
                    <div class="kpi-sub"><span class="pill pill-neu" id="pillClasses">Moy. — élèves</span></div>
                </div>
                <div class="kpi-card" onclick="showKPIDetail('presence')">
                    <div class="kpi-accent" style="background:var(--warning)"></div>
                    <div class="kpi-label">Taux de présence</div>
                    <div class="kpi-val"><span id="valPresence">—</span><span class="kpi-unit">%</span></div>
                    <div class="kpi-sub"><span class="pill pill-up" id="pillPresence">+0%</span><span id="lblMoisPresence">ce mois</span></div>
                </div>
                <div class="kpi-card" onclick="showKPIDetail('impayes')">
                    <div class="kpi-accent" style="background:var(--danger)"></div>
                    <div class="kpi-label">Frais impayés</div>
                    <div class="kpi-val" id="valImpayes">—</div>
                    <div class="kpi-sub"><span class="pill pill-dn" id="pillImpayes">0</span><span>vs mois dernier</span></div>
                </div>
            </div>

            <!-- Présences + Répartition -->
            <div class="row mt-1">
                <div class="col-lg-8">
                    <div class="dash-card">
                        <div class="dash-card-head">
                            <span class="dash-card-title"><span class="dot-terra"></span>Présences — 7 derniers jours</span>
                            <span class="dash-card-meta" id="lblMoisPresence2"></span>
                        </div>
                        <div class="dash-card-body">
                            <div class="chart-legend mb-2">
                                <span class="leg-item"><span class="leg-sq" style="background:var(--forest)"></span>Présents</span>
                                <span class="leg-item"><span class="leg-sq" style="background:var(--terra)"></span>Absents</span>
                            </div>
                            <div style="position:relative;height:200px;"><canvas id="chartPresence"></canvas></div>
                        </div>
                    </div>
                </div>
                <div class="col-lg-4">
                    <div class="dash-card">
                        <div class="dash-card-head"><span class="dash-card-title"><span class="dot-terra"></span>Répartition par niveau</span></div>
                        <div class="dash-card-body">
                            <div class="donut-wrap">
                                <canvas id="chartDonut" width="130" height="130"></canvas>
                                <div class="donut-legend" id="donutLegend"></div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Réussite + Frais + Indicateurs -->
            <div class="row mt-1">
                <div class="col-lg-4">
                    <div class="dash-card">
                        <div class="dash-card-head"><span class="dash-card-title"><span class="dot-terra"></span>Taux de réussite par classe</span></div>
                        <div class="dash-card-body" id="reussiteContainer"></div>
                    </div>
                </div>
                <div class="col-lg-4">
                    <div class="dash-card">
                        <div class="dash-card-head"><span class="dash-card-title"><span class="dot-terra"></span>Frais scolaires mensuels</span></div>
                        <div class="dash-card-body">
                            <div class="chart-legend mb-2">
                                <span class="leg-item"><span class="leg-sq" style="background:var(--forest-light)"></span>Payé</span>
                                <span class="leg-item"><span class="leg-sq" style="background:#f0d4c8"></span>Impayé</span>
                            </div>
                            <div style="position:relative;height:180px;"><canvas id="chartFrais"></canvas></div>
                        </div>
                    </div>
                </div>
                <div class="col-lg-4">
                    <div class="dash-card">
                        <div class="dash-card-head"><span class="dash-card-title"><span class="dot-terra"></span>Indicateurs clés</span></div>
                        <div class="dash-card-body">
                            <div class="gauge-row" id="gaugeContainer"></div>
                            <div class="divider-line mt-3 mb-3"></div>
                            <div class="prog-item">
                                <div class="prog-head"><span class="prog-name">Garçons</span><span class="prog-pct" id="pctGarcons">—%</span></div>
                                <div class="prog-track">
                                    <div class="prog-fill" id="fillGarcons" style="background:var(--forest)"></div>
                                </div>
                            </div>
                            <div class="prog-item">
                                <div class="prog-head"><span class="prog-name">Filles</span><span class="prog-pct" id="pctFilles">—%</span></div>
                                <div class="prog-track">
                                    <div class="prog-fill" id="fillFilles" style="background:var(--terra)"></div>
                                </div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Retards & Absences + Activité récente -->
            <div class="row mt-1">
                <div class="col-lg-6">
                    <div class="dash-card">
                        <div class="dash-card-head">
                            <span class="dash-card-title"><span class="dot-terra"></span>Élèves — absences fréquentes</span>
                            <span class="dash-card-meta">Ce mois</span>
                        </div>
                        <div class="dash-card-body p-0">
                            <table class="dash-table">
                                <thead>
                                    <tr>
                                        <th>Élève</th>
                                        <th>Classe</th>
                                        <th>Retards & Absences</th>
                                        <th>Statut</th>
                                    </tr>
                                </thead>
                                <tbody id="tbodyAbsences"></tbody>
                            </table>
                        </div>
                    </div>
                </div>
                <div class="col-lg-6">
                    <div class="dash-card">
                        <div class="dash-card-head"><span class="dash-card-title"><span class="dot-terra"></span>Activité récente</span></div>
                        <div class="dash-card-body" id="activityFeed"></div>
                    </div>
                </div>
            </div>

            <!-- Agenda scolaire -->
            <div class="row mt-1">
                <div class="col-12">
                    <div class="dash-card">
                        <div class="dash-card-head">
                            <span class="dash-card-title"><span class="dot-terra"></span>Agenda scolaire</span>
                            <div class="cal-legend">
                                <span class="leg-item"><span class="leg-sq" style="background:var(--forest)"></span>Aujourd'hui</span>
                                <span class="leg-item"><span class="leg-sq" style="background:var(--terra)"></span>Événement</span>
                            </div>
                        </div>
                        <div class="dash-card-body" style="display:flex;gap:30px;align-items:flex-start;flex-wrap:wrap;">
                            <div style="flex:0 0 260px;max-width:260px;">
                                <div id="calendarGrid" class="mini-cal" style="gap:4px;"></div>
                            </div>
                            <div style="flex:1;min-width:200px;">
                                <div class="event-list" id="eventList"></div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

        </div>
    </section>
</div>

<%-- ═══════════════════════════════════════════════════════════════════════
     MODALS — injectés dans #spa-modals du shell
═══════════════════════════════════════════════════════════════════════ --%>
<div id="spa-modals-frag">
    <!-- MODAL BULLETIN -->
    <div id="bulletinModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3>Éditer le bulletin</h3>
                <button type="button" class="btn-close-modal" onclick="closeModal()">&times;</button>
            </div>
            <div class="modal-body" id="bulletinModalBody"></div>
            <div class="modal-footer">
                <button type="button" class="btn btn-primary" onclick="saveBulletin()">Enregistrer</button>
                <button type="button" class="btn btn-danger" onclick="closeModal()">Annuler</button>
            </div>
        </div>
    </div>

    <!-- MODAL PAIEMENT -->
    <div id="paymentModal" class="modal">
        <div class="modal-content payment-modal">
            <div class="modal-header">
                <h3><i class="fas fa-money-bill-wave"></i> Enregistrer un paiement</h3>
                <button type="button" class="btn-close-modal" onclick="closePaymentModal()">&times;</button>
            </div>
            <div class="modal-body">
                <div class="form-group">
                    <label>Élève</label>
                    <select id="paymentStudent" class="form-control" required onchange="updatePaymentInfo()">
                        <option value="">Sélectionner un élève</option>
                    </select>
                </div>
                <div id="paymentInfo" class="payment-detail" style="display: none;">
                    <p><strong>Informations du compte :</strong></p>
                    <p>Montant total: <span id="infoTotal">0</span> Ar</p>
                    <p>Déjà payé: <span id="infoPaye">0</span> Ar</p>
                    <p>Reste à payer: <span id="infoReste" style="font-weight: bold;">0</span> Ar</p>
                </div>
                <div class="form-group">
                    <label>Montant du paiement (Ar)</label>
                    <input type="number" id="paymentAmount" class="form-control" placeholder="Saisir le montant" step="1000" min="0" required>
                </div>
                <div class="form-group">
                    <label>Date du paiement</label>
                    <input type="date" id="paymentDate" class="form-control" required>
                </div>
                <div class="form-group">
                    <label>Mode de paiement</label>
                    <select id="paymentMethod" class="form-control">
                        <option value="Espèces">Espèces</option>
                        <option value="Chèque">Chèque</option>
                        <option value="Virement bancaire">Virement bancaire</option>
                        <option value="Mobile Money">Mobile Money</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Référence / Numéro de reçu</label>
                    <input type="text" id="paymentRef" class="form-control" placeholder="Optionnel">
                </div>
                <div class="form-group">
                    <label>Commentaire</label>
                    <textarea id="paymentComment" class="form-control" rows="2" placeholder="Commentaire..."></textarea>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-primary" onclick="savePayment()"><i class="fas fa-save"></i> Enregistrer</button>
                <button type="button" class="btn btn-danger" onclick="closePaymentModal()"><i class="fas fa-times"></i> Annuler</button>
            </div>
        </div>
    </div>

    <!-- MODAL ÉLÈVE -->
    <div id="eleveModal" class="modal">
        <div class="modal-content modal-eleve">
            <div class="modal-header">
                <h3 id="eleveModalTitle"><i class="fas fa-user-plus"></i> Ajouter un élève</h3>
                <button type="button" class="btn-close-modal" onclick="closeEleveModal()">&times;</button>
            </div>
            <div class="modal-body">
                <div class="form-row">
                    <div class="form-group">
                        <label>Matricule *</label>
                        <input type="text" id="eleveMatricule" class="form-control" placeholder="Ex: 2024001" required>
                    </div>
                    <div class="form-group">
                        <label>Nom complet *</label>
                        <input type="text" id="eleveNom" class="form-control" placeholder="Nom et prénom" required>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Classe *</label>
                        <select id="eleveClasse" class="form-control" required>
                            <option value="">Sélectionner une classe</option>
                            <option value="6ème A">6ème A</option>
                            <option value="6ème B">6ème B</option>
                            <option value="5ème A">5ème A</option>
                            <option value="5ème B">5ème B</option>
                            <option value="4ème A">4ème A</option>
                            <option value="4ème B">4ème B</option>
                            <option value="3ème A">3ème A</option>
                            <option value="3ème B">3ème B</option>
                            <option value="2nde A">2nde A</option>
                            <option value="2nde B">2nde B</option>
                            <option value="1ère A">1ère A</option>
                            <option value="1ère B">1ère B</option>
                            <option value="Tle C">Tle C</option>
                            <option value="Tle D">Tle D</option>
                        </select>
                    </div>
                    <div class="form-group">
                        <label>Statut</label>
                        <select id="eleveStatut" class="form-control">
                            <option value="actif">Actif</option>
                            <option value="inactif">Inactif</option>
                            <option value="suspendu">Suspendu</option>
                        </select>
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Email</label>
                        <input type="email" id="eleveEmail" class="form-control" placeholder="email@exemple.com">
                    </div>
                    <div class="form-group">
                        <label>Téléphone</label>
                        <input type="tel" id="eleveTelephone" class="form-control" placeholder="032 12 345 67">
                    </div>
                </div>
                <div class="form-row">
                    <div class="form-group">
                        <label>Date de naissance</label>
                        <input type="date" id="eleveDateNaiss" class="form-control">
                    </div>
                    <div class="form-group">
                        <label>Genre</label>
                        <select id="eleveGenre" class="form-control">
                            <option value="M">Masculin</option>
                            <option value="F">Féminin</option>
                        </select>
                    </div>
                </div>
                <div class="form-group">
                    <label>Adresse</label>
                    <textarea id="eleveAdresse" class="form-control" rows="2" placeholder="Adresse complète"></textarea>
                </div>
                <div class="form-group">
                    <label>Parent / Tuteur</label>
                    <input type="text" id="eleveParent" class="form-control" placeholder="Nom du parent/tuteur">
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-primary" onclick="saveEleve()"><i class="fas fa-save"></i> Enregistrer</button>
                <button type="button" class="btn btn-danger" onclick="closeEleveModal()"><i class="fas fa-times"></i> Annuler</button>
            </div>
        </div>
    </div>

    <!-- MODAL CONFIRMATION SUPPRESSION -->
    <div id="confirmDeleteModal" class="modal">
        <div class="modal-content" style="max-width: 400px;">
            <div class="modal-header">
                <h3><i class="fas fa-trash-alt" style="color: var(--danger);"></i> Confirmer la suppression</h3>
                <button type="button" class="btn-close-modal" onclick="closeConfirmModal()">&times;</button>
            </div>
            <div class="modal-body">
                <p>Êtes-vous sûr de vouloir supprimer cet élément ?</p>
                <p id="deleteEleveName" style="font-weight: bold; margin-top: 10px;"></p>
                <p class="text-danger" style="font-size: 12px; margin-top: 10px;">Cette action est irréversible.</p>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-danger" onclick="confirmDeleteEleve()"><i class="fas fa-trash"></i> Supprimer</button>
                <button type="button" class="btn btn-secondary" onclick="closeConfirmModal()"><i class="fas fa-times"></i> Annuler</button>
            </div>
        </div>
    </div>

    <!-- MODAL AJOUT BULLETIN -->
    <div id="addBulletinModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3><i class="fas fa-plus-circle"></i> Ajouter un bulletin</h3>
                <button type="button" class="btn-close-modal" onclick="closeAddBulletinModal()">&times;</button>
            </div>
            <div class="modal-body">
                <div class="form-group">
                    <label>Élève *</label>
                    <select id="bulletinStudent" class="form-control" required>
                        <option value="">Sélectionner un élève</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Matière *</label>
                    <select id="bulletinSubject" class="form-control" required>
                        <option value="">Sélectionner une matière</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Note (0-20) *</label>
                    <input type="number" id="bulletinGrade" class="form-control" step="0.5" min="0" max="20" required>
                </div>
                <div class="form-group">
                    <label>Coefficient</label>
                    <input type="number" id="bulletinCoeff" class="form-control" value="1" step="0.5" min="0.5">
                </div>
                <div class="form-group">
                    <label>Période / Trimestre</label>
                    <select id="bulletinPeriod" class="form-control">
                        <option value="T1">1er Trimestre</option>
                        <option value="T2">2ème Trimestre</option>
                        <option value="T3">3ème Trimestre</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Commentaire</label>
                    <textarea id="bulletinComment" class="form-control" rows="2" placeholder="Observations..."></textarea>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-primary" onclick="saveNewBulletin()"><i class="fas fa-save"></i> Enregistrer</button>
                <button type="button" class="btn btn-danger" onclick="closeAddBulletinModal()">Annuler</button>
            </div>
        </div>
    </div>

    <!-- MODAL SIGNALER ABSENCE -->
    <div id="signalAbsenceModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3><i class="fas fa-exclamation-triangle"></i> Signaler absence / retard</h3>
                <button type="button" class="btn-close-modal" onclick="closeSignalModal()">&times;</button>
            </div>
            <div class="modal-body">
                <div class="form-group">
                    <label>Élève *</label>
                    <select id="absenceStudent" class="form-control" required>
                        <option value="">Sélectionner un élève</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Type *</label>
                    <select id="absenceType" class="form-control" required>
                        <option value="absence">Absence</option>
                        <option value="retard">Retard</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Date *</label>
                    <input type="date" id="absenceDate" class="form-control" required>
                </div>
                <div class="form-group">
                    <label>Durée (en heures)</label>
                    <input type="number" id="absenceDuration" class="form-control" step="0.5" min="0" value="1">
                </div>
                <div class="form-group">
                    <label>Motif</label>
                    <textarea id="absenceReason" class="form-control" rows="2" placeholder="Motif de l'absence/retard..."></textarea>
                </div>
                <div class="form-group">
                    <label>Justifiée ?</label>
                    <select id="absenceJustified" class="form-control">
                        <option value="non">Non</option>
                        <option value="oui">Oui</option>
                    </select>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-primary" onclick="saveAbsence()"><i class="fas fa-save"></i> Enregistrer</button>
                <button type="button" class="btn btn-danger" onclick="closeSignalModal()">Annuler</button>
            </div>
        </div>
    </div>

    <!-- MODAL JUSTIFIER ABSENCE -->
    <div id="justifyModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3><i class="fas fa-check-circle"></i> Justifier l'absence</h3>
                <button type="button" class="btn-close-modal" onclick="closeJustifyModal()">&times;</button>
            </div>
            <div class="modal-body">
                <p><strong>Élève:</strong> <span id="justifyStudentName"></span></p>
                <div class="form-group">
                    <label>Date de l'absence</label>
                    <input type="date" id="justifyDate" class="form-control">
                </div>
                <div class="form-group">
                    <label>Justificatif</label>
                    <textarea id="justifyReason" class="form-control" rows="3" placeholder="Motif de justification..."></textarea>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-success" onclick="confirmJustify()"><i class="fas fa-check"></i> Justifier</button>
                <button type="button" class="btn btn-danger" onclick="closeJustifyModal()">Annuler</button>
            </div>
        </div>
    </div>
</div>

<%-- Scripts spécifiques (data-spa-page pour gestion par spa.js) --%>
<script src="js/dashboard.js?v=<%=AuthHelper.Version %>" data-spa-page="dashboard"></script>
<script src="js/script.js?v=<%=AuthHelper.Version %>" data-spa-page="dashboard"></script>