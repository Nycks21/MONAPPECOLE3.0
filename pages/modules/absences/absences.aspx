<%@ Page Language="C#" AutoEventWireup="true" CodeFile="absences.cs" Inherits="absences" %>
<%--
    absences.aspx — Page ENFANT compatible SPA
    ⚠️ IMPORTANT : Cette page ne doit PAS contenir de structure HTML complète !
    Elle fournit UNIQUEMENT les fragments pour injection dans shell.aspx
--%>

<%-- CSS spécifique à cette page (data-spa-page pour gestion par spa.js) --%>
<link rel="stylesheet" href="css/style.css?v=<%=AuthHelper.Version %>" data-spa-page="absences">

<%-- META SPA pour titre et breadcrumb --%>
<meta name="spa-title" content="Retards &amp; Absences">
<meta name="spa-breadcrumb" content="Retards &amp; Absences">

<%-- ═══════════════════════════════════════════════════════════════════════
     FRAGMENT PRINCIPAL — injecté dans #spa-content du shell
═══════════════════════════════════════════════════════════════════════ --%>
<div id="spa-fragment">
    <section class="content" id="section-absences">
        <div class="dash-card">
            <div class="dash-card-head">
                <span class="dash-card-title">
                    <i class="fas fa-calendar-times"></i> Retards &amp; Absences
                </span>
                <button type="button" class="btn btn-success btn-sm" onclick="window.absencesManager.openSignalModal()">
                    <i class="fas fa-plus"></i> Signaler absence / retard
                </button>
            </div>

            <div class="dash-card-body">
                <!-- Cartes statistiques -->
                <div class="absence-stats" id="absenceStatsContainer">
                    <div class="absence-stat-card">
                        <div class="stat-icon">
                            <i class="fas fa-calendar-times" style="color:#dc3545;"></i>
                        </div>
                        <div class="stat-info">
                            <div class="stat-value" id="totalAbsencesVal">—</div>
                            <div class="stat-label">Total absences</div>
                        </div>
                    </div>
                    <div class="absence-stat-card">
                        <div class="stat-icon">
                            <i class="fas fa-clock" style="color:#ffc107;"></i>
                        </div>
                        <div class="stat-info">
                            <div class="stat-value" id="totalRetardsVal">—</div>
                            <div class="stat-label">Total retards</div>
                        </div>
                    </div>
                    <div class="absence-stat-card">
                        <div class="stat-icon">
                            <i class="fas fa-exclamation-triangle" style="color:#dc3545;"></i>
                        </div>
                        <div class="stat-info">
                            <div class="stat-value" id="totalCritiquesVal">—</div>
                            <div class="stat-label">Non justifiées</div>
                        </div>
                    </div>
                </div>

                <!-- Tableau -->
                <div style="overflow-x:auto;width:100%;border:1px solid #dee2e6;border-radius:8px;margin-top:20px;">
                    <table class="dash-table" style="table-layout:fixed;width:1200px;min-width:100%;border-collapse:collapse;">
                        <thead>
                            <tr style="background-color:#f8f9fa;text-align:center;">
                                <th style="width:80px;">Année</th>
                                <th style="width:130px;">Matricule</th>
                                <th style="width:180px;">Élève</th>
                                <th style="width:120px;">Classe</th>
                                <th style="width:100px;">Type</th>
                                <th style="width:120px;">Date début</th>
                                <th style="width:120px;">Date fin</th>
                                <th style="width:80px;">Durée</th>
                                <th style="width:100px;">Justifiée</th>
                                <th style="width:200px;">Motif</th>
                                <th style="width:120px;">Actions</th>
                            </tr>
                        </thead>
                        <tbody id="absencesTableBody">
                            <tr>
                                <td colspan="11" style="text-align:center;padding:40px;color:#6c757d;">
                                    <i class="fas fa-spinner fa-spin" style="font-size:24px;display:block;margin-bottom:10px;"></i>
                                    Chargement des absences…
                                <tr>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
    </section>
</div>

<%-- ═══════════════════════════════════════════════════════════════════════
     MODALS — injectés dans #spa-modals du shell
═══════════════════════════════════════════════════════════════════════ --%>
<div id="spa-modals-frag">
    <!-- MODAL SIGNALER ABSENCE / RETARD -->
    <div id="signalAbsenceModal" class="modal">
        <div class="modal-content" style="max-width:600px;">
            <div class="modal-header">
                <h3><i class="fas fa-exclamation-triangle"></i> Signaler absence / retard</h3>
                <button type="button" class="btn-close-modal" onclick="window.absencesManager.closeSignalModal()">&times;</button>
            </div>
            <div class="modal-body">
                <div class="form-group">
                    <label>Matricule / Élève *</label>
                    <select id="absenceMatricule" class="form-control" required>
                        <option value="">Chargement…</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Nom de l'élève</label>
                    <input type="text" id="absenceStudent" class="form-control" readonly>
                </div>
                <div class="form-group">
                    <label>Classe</label>
                    <input type="text" id="absenceClasse" class="form-control" readonly>
                </div>
                <div class="form-group">
                    <label>Type *</label>
                    <select id="absenceType" class="form-control" required>
                        <option value="absence">Absence</option>
                        <option value="retard">Retard</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Date début *</label>
                    <input type="date" id="absenceDateD" class="form-control" required>
                </div>
                <div class="form-group">
                    <label>Date fin *</label>
                    <input type="date" id="absenceDateF" class="form-control" required>
                </div>
                <div class="form-group">
                    <label>Heure (pour les retards)</label>
                    <input type="time" id="absenceTime" class="form-control">
                </div>
                <div class="form-group">
                    <label>Durée (en heures)</label>
                    <input type="number" id="absenceDuration" class="form-control" step="0.5" min="0" value="1">
                </div>
                <div class="form-group">
                    <label>Motif</label>
                    <textarea id="absenceReason" class="form-control" rows="2" placeholder="Motif de l'absence/retard…"></textarea>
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
                <button type="button" class="btn btn-primary" onclick="window.absencesManager.saveAbsence()">
                    <i class="fas fa-save"></i> Enregistrer
                </button>
                <button type="button" class="btn btn-danger" onclick="window.absencesManager.closeSignalModal()">Annuler</button>
            </div>
        </div>
    </div>

    <!-- MODAL JUSTIFIER ABSENCE -->
    <div id="justifyModal" class="modal">
        <div class="modal-content" style="max-width:500px;">
            <div class="modal-header">
                <h3><i class="fas fa-check-circle"></i> Justifier l'absence</h3>
                <button type="button" class="btn-close-modal" onclick="window.absencesManager.closeJustifyModal()">&times;</button>
            </div>
            <div class="modal-body">
                <p><strong>Élève :</strong> <span id="justifyStudentName"></span></p>
                <div class="form-group">
                    <label>Date de l'absence</label>
                    <input type="date" id="justifyDate" class="form-control">
                </div>
                <div class="form-group">
                    <label>Justificatif</label>
                    <textarea id="justifyReason" class="form-control" rows="3" placeholder="Motif de justification…"></textarea>
                </div>
                <div class="form-group">
                    <label>Pièce jointe (optionnel)</label>
                    <input type="file" id="justifyFile" class="form-control">
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-success" onclick="window.absencesManager.confirmJustify()">
                    <i class="fas fa-check"></i> Justifier
                </button>
                <button type="button" class="btn btn-danger" onclick="window.absencesManager.closeJustifyModal()">Annuler</button>
            </div>
        </div>
    </div>
</div>

<%-- Scripts spécifiques (data-spa-page pour gestion par spa.js) --%>
<script src="js/absences.js?v=<%=AuthHelper.Version %>" data-spa-page="absences"></script>