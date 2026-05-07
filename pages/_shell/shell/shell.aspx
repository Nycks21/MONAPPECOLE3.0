<%@ Page Language="C#" AutoEventWireup="true" CodeFile="shell.cs" Inherits="shell" %>
<!DOCTYPE html>
<html lang="fr">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Gestion Scolaire</title>

    <link rel="stylesheet" href="../../_assets/css/all.min.css?v=<%=AuthHelper.Version %>">
    <link rel="stylesheet" href="../../_assets/css/fontawesome.css?v=<%=AuthHelper.Version %>">
    <link rel="stylesheet" href="../../_assets/css/fontawesome.min.css?v=<%=AuthHelper.Version %>">
    <link rel="stylesheet" href="../../_assets/css/global.css?v=<%=AuthHelper.Version %>">
</head>

<body class="hold-transition"
      data-version="<%=AuthHelper.Version %>"
      data-spa-default="accueil/dashboards/index.aspx">

    <form id="form1" runat="server">
        <div class="wrapper">

            <!-- TOPBAR -->
            <nav class="main-header">
                <ul class="navbar-nav">
                    <li class="nav-item">
                        <a class="nav-link" id="menuToggle" role="button">
                            <i class="fas fa-bars"></i>
                        </a>
                    </li>
                </ul>
                <ul class="navbar-nav ml-auto">
                    <li class="nav-item" style="position:relative;">
                        <a class="nav-link" id="notifToggle" title="Notifications">
                            <i class="fas fa-bell"></i>
                            <span class="badge-notif" id="badgeNotif">3</span>
                        </a>
                        <div class="dropdown-menu" id="notifDropdown">
                            <span class="dropdown-header">3 notifications</span>
                            <div class="dropdown-divider"></div>
                            <a href="#" class="dropdown-item">
                                <i class="fas fa-user-plus mr-2"></i> Nouvel élève inscrit
                                <span style="float:right;font-size:11px;">23 min</span>
                            </a>
                            <a href="#" class="dropdown-item">
                                <i class="fas fa-exclamation-circle mr-2"></i> Absence signalée
                                <span style="float:right;font-size:11px;">1h</span>
                            </a>
                            <a href="#" class="dropdown-item">
                                <i class="fas fa-money-bill mr-2"></i> Paiement reçu
                                <span style="float:right;font-size:11px;">2h</span>
                            </a>
                        </div>
                    </li>
                    <li class="nav-item">
                        <a href="javascript:void(0)" class="nav-link" id="fullscreenToggle" title="Plein écran">
                            <i class="fas fa-expand-arrows-alt"></i>
                        </a>
                    </li>
                    <li class="nav-item">
                        <a href="../../../auth/Logout.aspx" class="nav-link" title="Se déconnecter">
                            <i class="fas fa-sign-out-alt"></i>
                        </a>
                    </li>
                </ul>
            </nav>

            <!-- SIDEBAR -->
            <aside class="main-sidebar" id="sidebar">
                <a href="javascript:void(0)" class="brand-link" data-spa-href="accueil/dashboards/index.aspx">
                    <img src="data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='33' height='33' viewBox='0 0 33 33'%3E%3Ccircle cx='16.5' cy='16.5' r='16.5' fill='%23007bff'/%3E%3Ctext x='16.5' y='22' font-size='16' font-weight='bold' text-anchor='middle' fill='white'%3EGS%3C/text%3E%3C/svg%3E"
                        alt="Logo" class="brand-image">
                    <span class="brand-text">Gestion Scolaire</span>
                </a>

                <div class="sidebar">
                    <div class="user-panel">
                        <i class="fas fa-user-tie"></i>
                        <span id="navbarUsername"><%=AuthHelper.GetUsername() %></span>
                    </div>

                    <nav>
                        <ul class="nav-pills">
                            <!-- ACCUEIL -->
                            <li class="nav-item">
                                <div class="nav-section">ACCUEIL</div>
                                <a href="javascript:void(0)" class="nav-link" data-spa-href="accueil/dashboards/index.aspx">
                                    <div style="width:30px;text-align:center;margin-right:10px;">
                                        <i class="fas fa-chalkboard"></i>
                                    </div>
                                    <span>Dashboard</span>
                                </a>
                            </li>

                            <!-- MODULES -->
                            <li class="nav-item">
                                <div class="nav-section">MODULES</div>
                                <a href="javascript:void(0)" class="nav-link" data-spa-href="modules/eleves/eleves.aspx">
                                    <div style="width:30px;text-align:center;margin-right:10px;">
                                        <i class="fas fa-users"></i>
                                    </div>
                                    <span>Liste des élèves</span>
                                </a>
                                <a href="javascript:void(0)" class="nav-link" data-spa-href="modules/absences/absences.aspx">
                                    <div style="width:30px;text-align:center;margin-right:10px;">
                                        <i class="fas fa-calendar-times"></i>
                                    </div>
                                    <span>Retards &amp; Absences</span>
                                </a>
                                <a href="javascript:void(0)" class="nav-link" data-spa-href="modules/frais/frais.aspx">
                                    <div style="width:30px;text-align:center;margin-right:10px;">
                                        <i class="fas fa-money-bill-wave"></i>
                                    </div>
                                    <span>Frais scolaires</span>
                                </a>
                                <a href="javascript:void(0)" class="nav-link" data-spa-href="modules/bulletins/bulletins.aspx">
                                    <div style="width:30px;text-align:center;margin-right:10px;">
                                        <i class="fas fa-file-alt"></i>
                                    </div>
                                    <span>Bulletins</span>
                                </a>
                            </li>

                            <!-- PARAMÈTRES -->
                            <li class="nav-item">
                                <div class="nav-section">PARAMÈTRES</div>
                                <a href="javascript:void(0)" class="nav-link" data-spa-href="parametres/niveaux/niveaux.aspx">
                                    <div style="width:30px;text-align:center;margin-right:10px;">
                                        <i class="fas fa-layer-group"></i>
                                    </div>
                                    <span>Niveaux</span>
                                </a>
                                <a href="javascript:void(0)" class="nav-link" data-spa-href="parametres/salles/salles.aspx">
                                    <div style="width:30px;text-align:center;margin-right:10px;">
                                        <i class="fas fa-door-open"></i>
                                    </div>
                                    <span>Salles</span>
                                </a>
                                <a href="javascript:void(0)" class="nav-link" data-spa-href="parametres/classes/classes.aspx">
                                    <div style="width:30px;text-align:center;margin-right:10px;">
                                        <i class="fas fa-folder"></i>
                                    </div>
                                    <span>Classes</span>
                                </a>
                                <a href="javascript:void(0)" class="nav-link" data-spa-href="parametres/matieres/matieres.aspx">
                                    <div style="width:30px;text-align:center;margin-right:10px;">
                                        <i class="fas fa-book"></i>
                                    </div>
                                    <span>Matières</span>
                                </a>
                            </li>

                            <!-- ADMINISTRATION -->
                            <% if (AuthHelper.IsAdmin() || AuthHelper.IsSuperAdmin()) { %>
                            <li class="nav-item">
                                <div class="nav-section">ADMINISTRATION</div>
                                <a href="javascript:void(0)" class="nav-link" data-spa-href="administrations/utilitaires/utilitaires.aspx">
                                    <div style="width:30px;text-align:center;margin-right:10px;">
                                        <i class="fas fa-cogs"></i>
                                    </div>
                                    <span>Utilitaires</span>
                                </a>
                                <a href="javascript:void(0)" class="nav-link" data-spa-href="administrations/annee/annee.aspx">
                                    <div style="width:30px;text-align:center;margin-right:10px;">
                                        <i class="fas fa-calendar-alt"></i>
                                    </div>
                                    <span>Années</span>
                                </a>
                                <a href="javascript:void(0)" class="nav-link" data-spa-href="administrations/utilisateur/utilisateur.aspx">
                                    <div style="width:30px;text-align:center;margin-right:10px;">
                                        <i class="fas fa-user-shield"></i>
                                    </div>
                                    <span>Utilisateurs</span>
                                </a>
                            </li>
                            <% } %>
                            <% if (AuthHelper.IsSuperAdmin()) { %>
                            <li class="nav-item">
                                <a href="javascript:void(0)" class="nav-link" data-spa-href="administrations/requete/requetes.aspx">
                                    <div style="width:30px;text-align:center;margin-right:10px;">
                                        <i class="fas fa-database"></i>
                                    </div>
                                    <span>Requêtes SQL</span>
                                </a>
                            </li>
                            <% } %>
                        </ul>
                    </nav>
                </div>
            </aside>

            <!-- CONTENT WRAPPER -->
            <div class="content-wrapper" id="contentWrapper">
                <div class="content-header">
                    <div class="container-fluid">
                        <div class="row">
                            <div class="col-lg-6">
                                <h1 id="dynPageTitle">Tableau de bord</h1>
                            </div>
                            <div class="col-lg-6">
                                <ol class="breadcrumb">
                                    <li class="breadcrumb-item">Modules</li>
                                    <li class="breadcrumb-item active" id="dynBreadcrumb">Tableau de bord</li>
                                </ol>
                            </div>
                        </div>
                    </div>
                </div>

                <div id="spa-content">
                    <div class="container-fluid">
                        <div class="text-center p-5">
                            <i class="fas fa-spinner fa-pulse fa-3x text-primary"></i>
                            <p class="mt-3">Chargement en cours...</p>
                        </div>
                    </div>
                </div>
            </div>

            <!-- SPINNER -->
            <div id="spinnerOverlay" style="display:none;">
                <div class="spinner"></div>
            </div>

            <!-- ZONE MODALS SPA -->
            <div id="spa-modals"></div>

        </div>
    </form>

    <script src="../../_assets/js/sweetalert2@11.js?v=<%=AuthHelper.Version %>"></script>
    <script src="../../_assets/js/global.js?v=<%=AuthHelper.Version %>"></script>
    <script src="../../_assets/js/spa.js?v=<%=AuthHelper.Version %>"></script>

    <script>
        (function() {
            // Menu toggle
            var menuToggle = document.getElementById('menuToggle');
            var sidebar = document.getElementById('sidebar');
            var contentWrapper = document.getElementById('contentWrapper');
            
            if (menuToggle && sidebar) {
                menuToggle.addEventListener('click', function() {
                    sidebar.classList.toggle('sidebar-collapse');
                    if (contentWrapper) {
                        if (sidebar.classList.contains('sidebar-collapse')) {
                            contentWrapper.style.marginLeft = '0';
                        } else {
                            contentWrapper.style.marginLeft = '280px';
                        }
                    }
                });
            }
            
            // Fullscreen
            var fullscreenBtn = document.getElementById('fullscreenToggle');
            if (fullscreenBtn) {
                fullscreenBtn.addEventListener('click', function() {
                    if (!document.fullscreenElement) {
                        document.documentElement.requestFullscreen().catch(function(err) {
                            console.error('Erreur plein écran:', err);
                        });
                    } else {
                        document.exitFullscreen();
                    }
                });
            }
            
            // Notifications
            var notifToggle = document.getElementById('notifToggle');
            var notifDropdown = document.getElementById('notifDropdown');
            if (notifToggle && notifDropdown) {
                notifToggle.addEventListener('click', function(e) {
                    e.stopPropagation();
                    notifDropdown.classList.toggle('show');
                });
                document.addEventListener('click', function() {
                    notifDropdown.classList.remove('show');
                });
            }
        })();
    </script>

</body>
</html>