<%@ Page Language="C#" AutoEventWireup="true" CodeFile="eleves.cs" Inherits="eleves" %>
<%--
    eleves.aspx — Page ENFANT compatible SPA
    ⚠️ IMPORTANT : Cette page ne doit PAS contenir de structure HTML complète !
    Elle fournit UNIQUEMENT les fragments pour injection dans shell.aspx
--%>

<%-- CSS spécifique à cette page --%>
<link rel="stylesheet" href="css/style.css?v=<%=AuthHelper.Version %>" data-spa-page="eleves">

<%-- META SPA pour titre et breadcrumb --%>
<meta name="spa-title" content="Gestion des élèves">
<meta name="spa-breadcrumb" content="Liste des élèves">

<%-- ═══════════════════════════════════════════════════════════════════════
     FRAGMENT PRINCIPAL — injecté dans #spa-content du shell
═══════════════════════════════════════════════════════════════════════ --%>
<div id="spa-fragment">
    <section class="content" id="section-eleves">
        <div class="dash-card">
            <div class="dash-card-head">
                <span class="dash-card-title"><i class="fas fa-users-cog"></i> Gestion des élèves</span>
                <div class="action-buttons">
                    <button type="button" class="btn btn-info btn-sm" onclick="window.elevesManager.showInitialFilterModal()">
                        <i class="fas fa-search"></i> Rechercher
                    </button>
                    <button type="button" class="btn btn-success btn-sm" onclick="window.elevesManager.openAddEleveModal()">
                        <i class="fas fa-plus"></i> Ajouter
                    </button>
                    <button type="button" class="btn btn-primary btn-sm" onclick="window.elevesManager.exportEleves()">
                        <i class="fas fa-download"></i> Imprimer
                    </button>
                    <button type="button" class="btn btn-outline-success btn-sm" onclick="window.elevesManager.exportElevesToExcelOnly()">
                        <i class="fas fa-file-excel"></i> Excel
                    </button>
                </div>
            </div>

            <div class="dash-card-body">
                <!-- Tableau -->
                <div style="overflow-x: auto; width: 100%; border: 1px solid #dee2e6; border-radius: 8px;">
                    <table class="dash-table" style="table-layout: fixed; width: 1200px; min-width: 100%; border-collapse: collapse;">
                        <thead>
                            <tr style="background-color: #f8f9fa; text-align: center;">
                                <th onclick="window.elevesManager.sortData('MATRICULE')" style="cursor:pointer; width: 100px;">
                                    MATRICULE <i class="fas fa-sort ml-1"></i>
                                </th>
                                <th onclick="window.elevesManager.sortData('ANNEE_TEXTE')" style="cursor:pointer; width: 80px;">
                                    ANNÉE <i class="fas fa-sort ml-1"></i>
                                </th>
                                <th onclick="window.elevesManager.sortData('NOM')" style="cursor:pointer; width: 150px;">
                                    NOM <i class="fas fa-sort ml-1"></i>
                                </th>
                                <th onclick="window.elevesManager.sortData('CLASSE_NOM')" style="cursor:pointer; width: 120px;">
                                    CLASSE <i class="fas fa-sort ml-1"></i>
                                </th>
                                <th onclick="window.elevesManager.sortData('EMAIL')" style="cursor:pointer; width: 150px;">
                                    EMAIL <i class="fas fa-sort ml-1"></i>
                                </th>
                                <th onclick="window.elevesManager.sortData('TELEPHONE')" style="cursor:pointer; width: 100px;">
                                    TÉLÉPHONE <i class="fas fa-sort ml-1"></i>
                                </th>
                                <th onclick="window.elevesManager.sortData('STATUT')" style="cursor:pointer; width: 80px;">
                                    STATUT <i class="fas fa-sort ml-1"></i>
                                </th>
                                <th style="width: 120px;">ACTIONS</th>
                            </tr>
                        </thead>
                        <tbody id="elevesTableBody">
                            <tr>
                                <td colspan="8" style="text-align:center;padding:40px;color:#6c757d;">
                                    <i class="fas fa-spinner fa-spin" style="font-size:24px;display:block;margin-bottom:10px;"></i>
                                    Chargement des élèves...
                                </td>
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
    <div id="eleveModal" class="modal">
        <div class="modal-content modal-eleve" style="max-width:700px;">
            <div class="modal-header">
                <h3 id="modalTitle"><i class="fas fa-users"></i> Ajouter un élève</h3>
                <button type="button" class="btn-close-modal" onclick="window.elevesManager.closeEleveModal()">&times;</button>
            </div>
            <div class="modal-body">
                <div class="form-row">
                    <label><span class="text-danger">* Champ obligatoire</span></label>
                </div>
                <br />

                <div class="row">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label>Année scolaire <span class="text-danger">*</span></label>
                            <select id="eleveAnnee" class="form-control" required>
                                <option value="">-- Sélectionner une année --</option>
                            </select>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label>Matricule <span class="text-danger">*</span></label>
                            <input type="text" id="eleveMatricule" class="form-control" placeholder="Ex: 2024001" required>
                        </div>
                    </div>
                </div>

                <div class="form-row">
                    <div class="form-group">
                        <label>Nom complet <span class="text-danger">*</span></label>
                        <input type="text" id="eleveNom" class="form-control" placeholder="Nom et prénom" required>
                    </div>
                </div>

                <div class="row">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label>Classe <span class="text-danger">*</span></label>
                            <select id="EleveClasse" class="form-control" required>
                                <option value="">-- Sélectionner une classe --</option>
                            </select>
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label>Email</label>
                            <input type="email" id="eleveEmail" class="form-control" placeholder="email@exemple.com">
                        </div>
                    </div>
                </div>

                <div class="row">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label>Date de naissance <span class="text-danger">*</span></label>
                            <input type="date" id="eleveDateNaiss" class="form-control">
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label>Genre <span class="text-danger">*</span></label>
                            <select id="eleveGenre" class="form-control">
                                <option value="M">Masculin</option>
                                <option value="F">Féminin</option>
                            </select>
                        </div>
                    </div>
                </div>

                <div class="form-group">
                    <label>Adresse <span class="text-danger">*</span></label>
                    <textarea id="eleveAdresse" class="form-control" rows="2" placeholder="Adresse complète" style="resize:vertical;min-height:120px;width:100%;box-sizing:border-box;"></textarea>
                </div>

                <div class="form-group">
                    <label>Parent / Tuteur <span class="text-danger">*</span></label>
                    <input type="text" id="eleveParent" class="form-control" placeholder="Nom du parent/tuteur">
                </div>

                <div class="row">
                    <div class="col-md-6">
                        <div class="form-group">
                            <label>Téléphone parent</label>
                            <input type="tel" id="eleveTelephone" class="form-control" placeholder="032 12 345 67">
                        </div>
                    </div>
                    <div class="col-md-6">
                        <div class="form-group">
                            <label>Statut <span class="text-danger">*</span></label>
                            <select id="eleveStatut" class="form-control">
                                <option value="actif">Actif</option>
                                <option value="inactif">Inactif</option>
                                <option value="suspendu">Suspendu</option>
                            </select>
                        </div>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-primary" onclick="window.elevesManager.saveEleve()">
                    <i class="fas fa-save"></i> Enregistrer
                </button>
                <button type="button" class="btn btn-danger" onclick="window.elevesManager.closeEleveModal()">
                    <i class="fas fa-times"></i> Annuler
                </button>
            </div>
        </div>
    </div>

    <!-- MODAL IMPORTATION -->
    <div id="modalImport" class="modal">
        <div class="modal-content" style="max-width: 600px;">
            <div class="modal-header">
                <h3>Importation élèves</h3>
                <button type="button" class="btn-close-modal" onclick="window.elevesManager.closeModal('modalImport')">&times;</button>
            </div>
            <div class="modal-body">
                <div class="form-group">
                    <label>Modèle N°</label>
                    <select id="importModele" class="form-control">
                        <option value="01">01 - IMPORTATIONS ÉLÈVES</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Source</label>
                    <div style="display: flex; gap: 10px;">
                        <input type="text" id="fileNameDisplay" class="form-control" readonly placeholder="Aucun fichier choisi">
                        <input type="file" id="excelFile" style="display:none" accept=".xlsx, .xls" onchange="window.elevesManager.updateFileName()">
                        <button type="button" class="btn btn-light border" onclick="document.getElementById('excelFile').click()">
                            <i class="fas fa-folder-open"></i> Parcourir
                        </button>
                    </div>
                </div>
            </div>
            <div class="modal-footer" style="background: #f4f4f4; justify-content: space-between;">
                <button type="button" class="btn btn-light border" onclick="window.elevesManager.openModal('modalMapping')">
                    <i class="fas fa-cog"></i> Voir paramétrage
                </button>
                <div style="display: flex; gap: 10px;">
                    <button type="button" class="btn btn-success" id="btnLaunchImport" onclick="window.elevesManager.launchImport()" disabled>
                        <i class="fas fa-check"></i> Lancer l'import
                    </button>
                    <button type="button" class="btn btn-light border" onclick="window.elevesManager.closeModal('modalImport')">
                        <i class="fas fa-history"></i> Historique
                    </button>
                </div>
            </div>
        </div>
    </div>

    <!-- MODAL MAPPAGE -->
    <div id="modalMapping" class="modal" style="z-index: 1100;">
        <div class="modal-content" style="max-width: 500px;">
            <div class="modal-header">
                <h3>Paramétrage des colonnes</h3>
                <button type="button" class="btn-close-modal" onclick="window.elevesManager.closeModal('modalMapping')">&times;</button>
            </div>
            <div class="modal-body">
                <table class="table table-sm">
                    <thead>
                        <tr>
                            <th>Champ Logiciel</th>
                            <th>Colonne Excel</th>
                        </tr>
                    </thead>
                    <tbody id="mappingTableBody">
                        <tr>
                            <td>Matricule</td>
                            <td><input type="text" class="form-control form-control-sm" data-field="MATRICULE" value="A"></td>
                        </tr>
                        <tr>
                            <td>Nom Complet</td>
                            <td><input type="text" class="form-control form-control-sm" data-field="NOM" value="B"></td>
                        </tr>
                        <tr>
                            <td>Classe</td>
                            <td><input type="text" class="form-control form-control-sm" data-field="CLASSE" value="C"></td>
                        </tr>
                    </tbody>
                </table>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-primary" onclick="window.elevesManager.saveMapping()">Enregistrer le modèle</button>
            </div>
        </div>
    </div>

    <!-- MODAL FILTRE RECHERCHE -->
    <div id="filterModal" class="modal">
        <div class="modal-content" style="max-width: 500px;">
            <div class="modal-header">
                <h3><i class="fas fa-search"></i> Rechercher un élève</h3>
                <button type="button" class="btn-close-modal" onclick="window.elevesManager.closeFilterModal()">&times;</button>
            </div>
            <div class="modal-body">
                <div class="form-group">
                    <label>Matricule</label>
                    <input type="text" id="filterMatricule" class="form-control" placeholder="Rechercher par matricule...">
                </div>
                <div class="form-group">
                    <label>Nom</label>
                    <input type="text" id="filterNom" class="form-control" placeholder="Rechercher par nom...">
                </div>
                <div class="form-group">
                    <label>Classe</label>
                    <select id="filterClasse" class="form-control">
                        <option value="">Toutes les classes</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Statut</label>
                    <select id="filterStatut" class="form-control">
                        <option value="">Tous</option>
                        <option value="actif">Actif</option>
                        <option value="inactif">Inactif</option>
                        <option value="suspendu">Suspendu</option>
                    </select>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-primary" onclick="window.elevesManager.applyFilter()">
                    <i class="fas fa-search"></i> Rechercher
                </button>
                <button type="button" class="btn btn-secondary" onclick="window.elevesManager.resetFilter()">
                    <i class="fas fa-undo"></i> Réinitialiser
                </button>
                <button type="button" class="btn btn-danger" onclick="window.elevesManager.closeFilterModal()">Fermer</button>
            </div>
        </div>
    </div>
</div>

<%-- Scripts spécifiques (data-spa-page pour gestion par spa.js) --%>
<script src="js/eleves.js?v=<%=AuthHelper.Version %>" data-spa-page="eleves"></script>