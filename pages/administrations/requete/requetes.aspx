<%@ Page Language="C#" AutoEventWireup="true" CodeFile="requetes.cs" Inherits="requetes" %>
<%--
    requetes.aspx — Page ENFANT compatible SPA
    ⚠️ IMPORTANT : Cette page ne doit PAS contenir de structure HTML complète !
    Elle fournit UNIQUEMENT les fragments pour injection dans shell.aspx
--%>

<%-- CSS spécifique à cette page --%>
<link rel="stylesheet" href="css/style.css?v=<%=AuthHelper.Version %>" data-spa-page="requetes">

<%-- META SPA pour titre et breadcrumb --%>
<meta name="spa-title" content="Console SQL">
<meta name="spa-breadcrumb" content="Requêtes SQL">

<%-- ═══════════════════════════════════════════════════════════════════════
     FRAGMENT PRINCIPAL — injecté dans #spa-content du shell
═══════════════════════════════════════════════════════════════════════ --%>
<div id="spa-fragment">
    <section class="content" id="section-requetes">

        <!-- 1. BLOC D'AUTHENTIFICATION -->
        <div class="dash-card" id="card_auth">
            <div class="dash-card-head">
                <span class="dash-card-title">
                    <% if (Session["IsAdminUnlocked"] != null && (bool)Session["IsAdminUnlocked"]) { %>
                        <i class="fas fa-lock-open text-success"></i>
                        <span class="text-success">Console SQL Active</span>
                    <% } else { %>
                        <i class="fas fa-lock text-danger"></i>
                        <span class="text-danger">Accès Restreint</span>
                    <% } %>
                </span>
            </div>
            <div class="dash-card-body">
                <div class="alert alert-info">
                    <i class="fas fa-key"></i> Veuillez saisir le mot de passe pour activer la console SQL.
                </div>
                <div class="form-inline">
                    <label class="mr-2">Mot de passe :</label>
                    <input type="password" id="sqlPassword" class="form-control" style="width:250px; display:inline-block;" placeholder="Entrez le code...">
                    <button type="button" id="btnValider" class="btn btn-primary" onclick="window.requetesManager.validatePassword()">
                        <i class="fas fa-unlock-alt"></i> Débloquer la console
                    </button>
                </div>
            </div>
        </div>

        <!-- 2. BLOC CONSOLE SQL (Masqué par défaut) -->
        <div class="dash-card" id="card_console" style="display:none;">
            <div class="dash-card-head">
                <span class="dash-card-title"><i class="fas fa-terminal"></i> Console SQL</span>
            </div>
            <div class="dash-card-body">
                <div class="alert alert-danger">
                    <i class="fas fa-exclamation-triangle"></i> <strong>Attention :</strong> Toute commande exécutée impacte directement la base de données de production.
                </div>

                <div class="mb-3">
                    <button type="button" class="btn btn-danger" onclick="window.requetesManager.executeCustomSQL()">
                        <i class="fas fa-play"></i> Exécuter la requête (Ctrl+Entrée)
                    </button>
                    <button type="button" class="btn btn-secondary" onclick="window.requetesManager.closeConsole()">
                        <i class="fas fa-times"></i> Fermer Console
                    </button>
                </div>

                <!-- Éditeur SQL -->
                <textarea id="sqlConsole" class="form-control" rows="8"
                    placeholder="Ex: SELECT * FROM NomTable"
                    style="font-family:'Consolas',monospace; background:#1e1e1e; color:#d4d4d4; padding:15px; resize:vertical; min-height:150px; width:100%; box-sizing:border-box;"></textarea>

                <div class="mt-2 text-right">
                    <small class="text-muted"><i class="fas fa-keyboard"></i> Raccourci : Ctrl + Entrée</small>
                </div>

                <!-- Zone de résultats -->
                <div id="sqlExecutionContainer" style="margin-top:20px; border:1px solid #dee2e6; border-radius:4px; background:#f8f9fa; min-height:100px;">
                    <div id="sqlExecutionResult" style="overflow-x:auto; padding:15px;">
                        <div style="text-align:center; color:#6c757d; padding:20px;">
                            <i class="fas fa-info-circle"></i> Les résultats de la requête s'afficheront ici après l'exécution.
                        </div>
                    </div>
                </div>
            </div>
        </div>

    </section>
</div>

<%-- ═══════════════════════════════════════════════════════════════════════
     SCRIPTS (data-spa-page pour gestion par spa.js)
═══════════════════════════════════════════════════════════════════════ --%>
<script src="js/script.js?v=<%=AuthHelper.Version %>" data-spa-page="requetes"></script>