﻿'use strict';

// ─────────────────────────────────────────────────────────────────────────────
// URLS DES HANDLERS
// ─────────────────────────────────────────────────────────────────────────────
var API = {
    executeSQL: '/pages/administrations/requete/handlers/ExecuteSQL.ashx',
    validatePassword: '/pages/administrations/requete/handlers/ValidatePassword.ashx'
};

// ── État de la pagination ──────────────────────────────────────────────────
var sqlCurrentPage = 1;
var sqlRowsPerPage = 10;
var sqlAllData = [];
var sqlAllColumns = [];

// ─────────────────────────────────────────────────────────────────────────────
// GESTIONNAIRE PRINCIPAL
// ─────────────────────────────────────────────────────────────────────────────
var RequetesManager = (function() {
    'use strict';

    // ─────────────────────────────────────────────────────────────────────────
    // INITIALISATION
    // ─────────────────────────────────────────────────────────────────────────
    function init() {
        console.log('[Requetes] Initialisation...');
        attachEventListeners();
        checkSessionStatus();
    }

    function attachEventListeners() {
        // Bouton de validation du mot de passe
        var btnValider = document.getElementById('btnValider');
        if (btnValider) {
            // Supprimer les anciens événements
            var newBtn = btnValider.cloneNode(true);
            btnValider.parentNode.replaceChild(newBtn, btnValider);
            newBtn.addEventListener('click', function() {
                validatePassword();
            });
        }
        
        // Bouton d'exécution SQL
        var btnExecute = document.getElementById('btnExecute');
        if (btnExecute) {
            var newExecuteBtn = btnExecute.cloneNode(true);
            btnExecute.parentNode.replaceChild(newExecuteBtn, btnExecute);
            newExecuteBtn.addEventListener('click', function() {
                executeCustomSQL();
            });
        }
        
        // Bouton fermer console
        var btnCloseConsole = document.getElementById('btnCloseConsole');
        if (btnCloseConsole) {
            var newCloseBtn = btnCloseConsole.cloneNode(true);
            btnCloseConsole.parentNode.replaceChild(newCloseBtn, btnCloseConsole);
            newCloseBtn.addEventListener('click', function() {
                closeConsole();
            });
        }
        
        // Zone d'édition SQL (Ctrl+Entrée)
        var area = document.getElementById('sqlConsole');
        if (area) {
            area.addEventListener('keydown', function(e) {
                if (e.ctrlKey && e.key === 'Enter') {
                    e.preventDefault();
                    executeCustomSQL();
                }
            });
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // VALIDATION MOT DE PASSE
    // ─────────────────────────────────────────────────────────────────────────
    async function validatePassword() {
        var password = document.getElementById('sqlPassword')?.value;
        
        if (!password) {
            if (typeof Swal !== 'undefined') {
                Swal.fire('Erreur', 'Veuillez saisir le mot de passe', 'warning');
            }
            return;
        }

        try {
            if (typeof window.showSpinner === 'function') window.showSpinner();

            var response = await fetch(API.validatePassword, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ password: password })
            });

            var result = await response.json();

            if (result.success) {
                // Cacher le bloc d'authentification
                var authCard = document.getElementById('card_auth');
                if (authCard) authCard.style.display = 'none';
                
                // Afficher la console SQL
                var consoleCard = document.getElementById('card_console');
                if (consoleCard) consoleCard.style.display = 'block';
                
                if (typeof Swal !== 'undefined') {
                    Swal.fire('Succès', 'Console SQL débloquée', 'success');
                }
            } else {
                if (typeof Swal !== 'undefined') {
                    Swal.fire('Erreur', result.message || 'Mot de passe incorrect', 'error');
                }
            }
        } catch (error) {
            console.error('Erreur:', error);
            if (typeof Swal !== 'undefined') {
                Swal.fire('Erreur', 'Erreur de connexion au serveur', 'error');
            }
        } finally {
            if (typeof window.hideSpinner === 'function') window.hideSpinner();
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // VÉRIFICATION SESSION
    // ─────────────────────────────────────────────────────────────────────────
    async function checkSessionStatus() {
        try {
            var response = await fetch(API.validatePassword, {
                method: 'GET',
                headers: { 'Content-Type': 'application/json' }
            });
            
            var result = await response.json();
            
            if (result.success && result.isUnlocked) {
                var authCard = document.getElementById('card_auth');
                if (authCard) authCard.style.display = 'none';
                
                var consoleCard = document.getElementById('card_console');
                if (consoleCard) consoleCard.style.display = 'block';
            }
        } catch (error) {
            console.log('[Requetes] Session non vérifiée');
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // FERMER CONSOLE
    // ─────────────────────────────────────────────────────────────────────────
    function closeConsole() {
        var consoleCard = document.getElementById('card_console');
        if (consoleCard) consoleCard.style.display = 'none';
        
        var authCard = document.getElementById('card_auth');
        if (authCard) authCard.style.display = 'block';
        
        var passwordInput = document.getElementById('sqlPassword');
        if (passwordInput) passwordInput.value = '';
    }

    // ─────────────────────────────────────────────────────────────────────────
    // EXÉCUTION SQL
    // ─────────────────────────────────────────────────────────────────────────
    function executeCustomSQL() {
        var queryArea = document.getElementById('sqlConsole');
        var resultDiv = document.getElementById('sqlExecutionResult');
        
        if (!queryArea || !queryArea.value.trim()) {
            if (typeof Swal !== 'undefined') {
                Swal.fire({ icon: 'error', title: 'Champ vide', text: 'Veuillez saisir une requête.' });
            }
            return;
        }

        var queryText = queryArea.value.trim();

        if (typeof Swal !== 'undefined') {
            Swal.fire({
                title: 'Confirmer l\'exécution ?',
                text: 'Action directe sur la base de données.',
                icon: 'warning',
                showCancelButton: true,
                confirmButtonText: 'Oui, exécuter'
            }).then(function(result) {
                if (result.isConfirmed) {
                    lancerExecution(queryText, resultDiv);
                }
            });
        } else {
            lancerExecution(queryText, resultDiv);
        }
    }

    async function lancerExecution(queryText, resultDiv) {
        if (typeof Swal !== 'undefined') {
            Swal.showLoading();
        }

        try {
            var response = await fetch(API.executeSQL, {
                method: 'POST',
                headers: { 'Content-Type': 'application/json' },
                body: JSON.stringify({ query: queryText })
            });

            var res = await response.json();

            if (typeof Swal !== 'undefined') {
                Swal.close();
            }

            if (res.success) {
                if (res.type === 'SELECT') {
                    sqlAllData = res.data || [];
                    sqlAllColumns = sqlAllData.length > 0 ? Object.keys(sqlAllData[0]) : [];
                    sqlCurrentPage = 1;
                    renderSqlTablePaged(resultDiv);
                } else {
                    if (resultDiv) {
                        resultDiv.innerHTML = '<div class="alert alert-success m-2">' + escapeHtml(res.message) + '</div>';
                    }
                    if (typeof Swal !== 'undefined') {
                        Swal.fire('Succès', res.message, 'success');
                    }
                }
            } else {
                if (resultDiv) {
                    resultDiv.innerHTML = '<div class="alert alert-danger m-2">' + escapeHtml(res.message) + '</div>';
                }
                if (typeof Swal !== 'undefined') {
                    Swal.fire('Erreur SQL', res.message, 'error');
                }
            }
        } catch (error) {
            console.error('Erreur:', error);
            if (typeof Swal !== 'undefined') {
                Swal.close();
                Swal.fire('Erreur', 'Erreur de communication avec le serveur.', 'error');
            }
            if (resultDiv) {
                resultDiv.innerHTML = '<div class="alert alert-danger m-2">Erreur de communication avec le serveur.</div>';
            }
        }
    }

    // ─────────────────────────────────────────────────────────────────────────
    // RENDU DU TABLEAU AVEC RESIZE
    // ─────────────────────────────────────────────────────────────────────────
    function renderSqlTablePaged(container) {
        if (!container) return;
        
        if (!sqlAllData || sqlAllData.length === 0) {
            container.innerHTML = '<div class="p-3 text-center">Aucun résultat.</div>';
            return;
        }

        var start = (sqlCurrentPage - 1) * sqlRowsPerPage;
        var end = Math.min(start + sqlRowsPerPage, sqlAllData.length);
        var pageData = sqlAllData.slice(start, end);
        var totalPages = Math.ceil(sqlAllData.length / sqlRowsPerPage);

        var controlBar = '<div style="padding:10px; background:#f8f9fa; border-bottom:1px solid #dee2e6; display:flex; justify-content:space-between; align-items:center; flex-wrap:wrap;">' +
                         '<span>Page ' + sqlCurrentPage + ' sur ' + totalPages + '</span>' +
                         '<span>Total: ' + sqlAllData.length + ' ligne(s)</span>' +
                         '<select id="rowsPerPageSelect" style="padding:5px; border-radius:4px; border:1px solid #dee2e6;">' + 
                         [10, 20, 50, 100].map(function(n){ return '<option '+(n==sqlRowsPerPage?'selected':'')+'>'+n+'</option>'; }).join('') + 
                         '</select></div>';

        var tableHtml = 
            '<div style="overflow-x:auto; border:1px solid #dee2e6;">' +
            '<table style="width:100%; min-width:600px; border-collapse:collapse; background:#fff;">' +
                '<thead style="background:#343a40; color:#fff;">' +
                '<tr>' +
                    sqlAllColumns.map(function(col) { 
                        return '<th style="padding:12px; text-align:left; border:1px solid #454d55; white-space:nowrap; position:relative; background:#343a40;">' + 
                                 escapeHtml(col) + 
                                 '<div class="resizer" style="width:5px; height:100%; position:absolute; top:0; right:0; cursor:col-resize;"></div>' +
                               '</th>'; 
                    }).join('') +
                '</td>' +
                '</thead>' +
                '<tbody>' +
                    pageData.map(function(row) {
                        return '<tr>' + sqlAllColumns.map(function(col) {
                            var val = row[col];
                            var display = formatNetDate(val);
                            return '<td style="padding:10px; border:1px solid #dee2e6; white-space:nowrap; overflow:hidden; text-overflow:ellipsis; font-size:13px; max-width:300px;" title="' + escapeHtml(display) + '">' + 
                                   (val === null ? '<i>null</i>' : escapeHtml(display)) + '</td>';
                        }).join('') + '</tr>';
                    }).join('') +
                '</tbody>' +
            '</table>' +
            '</div>';

        var pagination = buildPagination(totalPages);
        
        container.innerHTML = controlBar + tableHtml + pagination;

        // Attacher les événements après injection
        var rowsPerPageSelect = document.getElementById('rowsPerPageSelect');
        if (rowsPerPageSelect) {
            rowsPerPageSelect.addEventListener('change', function(e) {
                onRowsPerPageChange(e.target.value);
            });
        }

        // Réinitialiser les resize après injection
        setTimeout(function() {
            initResizers(container);
        }, 100);
    }

    function initResizers(container) {
        if (!container) return;
        
        container.querySelectorAll('.resizer').forEach(function(resizer) {
            // Supprimer les anciens listeners
            var newResizer = resizer.cloneNode(true);
            resizer.parentNode.replaceChild(newResizer, resizer);
            
            newResizer.addEventListener('mousedown', function(e) {
                e.preventDefault();
                var th = e.target.parentElement;
                var startX = e.pageX;
                var startWidth = th.offsetWidth;
                
                function onMouseMove(e) {
                    var newWidth = startWidth + (e.pageX - startX);
                    if (newWidth > 50) th.style.width = newWidth + 'px';
                }
                
                function onMouseUp() {
                    document.removeEventListener('mousemove', onMouseMove);
                    document.removeEventListener('mouseup', onMouseUp);
                }
                
                document.addEventListener('mousemove', onMouseMove);
                document.addEventListener('mouseup', onMouseUp);
            });
        });
    }

    function buildPagination(totalPages) {
        if (totalPages <= 1) return '';
        
        var html = '<div style="padding:15px; text-align:center; background:#f8f9fa; border-top:1px solid #dee2e6; display:flex; justify-content:center; gap:5px; flex-wrap:wrap;">';
        
        html += '<button type="button" class="pagination-btn" data-page="1" ' + (sqlCurrentPage === 1 ? 'disabled' : '') + '>&laquo;</button>';
        html += '<button type="button" class="pagination-btn" data-page="' + (sqlCurrentPage - 1) + '" ' + (sqlCurrentPage === 1 ? 'disabled' : '') + '>&lsaquo;</button>';
        
        var startPage = Math.max(1, sqlCurrentPage - 2);
        var endPage = Math.min(totalPages, startPage + 4);
        
        for (var i = startPage; i <= endPage; i++) {
            html += '<button type="button" class="pagination-btn ' + (i === sqlCurrentPage ? 'active' : '') + '" data-page="' + i + '">' + i + '</button>';
        }
        
        html += '<button type="button" class="pagination-btn" data-page="' + (sqlCurrentPage + 1) + '" ' + (sqlCurrentPage === totalPages ? 'disabled' : '') + '>&rsaquo;</button>';
        html += '<button type="button" class="pagination-btn" data-page="' + totalPages + '" ' + (sqlCurrentPage === totalPages ? 'disabled' : '') + '>&raquo;</button>';
        
        html += '</div>';
        
        // Attacher les événements après injection (sera fait dans renderSqlTablePaged)
        setTimeout(function() {
            document.querySelectorAll('.pagination-btn').forEach(function(btn) {
                if (!btn.hasAttribute('data-listener')) {
                    btn.setAttribute('data-listener', 'true');
                    var page = parseInt(btn.getAttribute('data-page'));
                    if (!isNaN(page)) {
                        btn.addEventListener('click', function() {
                            goToPage(page);
                        });
                    }
                }
            });
        }, 50);
        
        return html;
    }

    function goToPage(page) {
        var totalPages = Math.ceil(sqlAllData.length / sqlRowsPerPage);
        if (page < 1) page = 1;
        if (page > totalPages) page = totalPages;
        if (page === sqlCurrentPage) return;
        
        sqlCurrentPage = page;
        var resultDiv = document.getElementById('sqlExecutionResult');
        if (resultDiv) renderSqlTablePaged(resultDiv);
    }

    function onRowsPerPageChange(value) {
        sqlRowsPerPage = parseInt(value);
        sqlCurrentPage = 1;
        var resultDiv = document.getElementById('sqlExecutionResult');
        if (resultDiv) renderSqlTablePaged(resultDiv);
    }

    // ─────────────────────────────────────────────────────────────────────────
    // FONCTIONS UTILITAIRES
    // ─────────────────────────────────────────────────────────────────────────
    function formatNetDate(jsonDate) {
        if (typeof jsonDate !== 'string') return jsonDate;
        var regex = /\/Date\((\d+)\)\//;
        var match = jsonDate.match(regex);
        if (match) {
            var date = new Date(parseInt(match[1], 10));
            return ("0" + date.getDate()).slice(-2) + "/" + 
                   ("0" + (date.getMonth() + 1)).slice(-2) + "/" + 
                   date.getFullYear() + " " + 
                   ("0" + date.getHours()).slice(-2) + ":" + 
                   ("0" + date.getMinutes()).slice(-2) + ":" + 
                   ("0" + date.getSeconds()).slice(-2);
        }
        return jsonDate;
    }

    function escapeHtml(str) {
        if (!str) return '';
        return String(str)
            .replace(/&/g, '&amp;')
            .replace(/</g, '&lt;')
            .replace(/>/g, '&gt;')
            .replace(/"/g, '&quot;')
            .replace(/'/g, '&#39;');
    }

    // ─────────────────────────────────────────────────────────────────────────
    // API PUBLIQUE
    // ─────────────────────────────────────────────────────────────────────────
    return {
        init: init,
        validatePassword: validatePassword,
        closeConsole: closeConsole,
        executeCustomSQL: executeCustomSQL,
        renderSqlTablePaged: renderSqlTablePaged,
        goToPage: goToPage,
        onRowsPerPageChange: onRowsPerPageChange
    };

})();

// ─────────────────────────────────────────────────────────────────────────────
// INITIALISATION
// ─────────────────────────────────────────────────────────────────────────────
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', function() {
        window.requetesManager = RequetesManager;
        window.requetesManager.init();
    });
} else {
    window.requetesManager = RequetesManager;
    window.requetesManager.init();
}