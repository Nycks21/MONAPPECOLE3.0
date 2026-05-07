'use strict';

// ─────────────────────────────────────────────────────────────────────────────
// URLS DES HANDLERS — chemins absolus depuis la racine du site
// ─────────────────────────────────────────────────────────────────────────────
var API = {
    getAbsences: '/pages/modules/absences/handlers/GetAbsence.ashx',
    getEleves: '/pages/modules/eleves/handlers/GetEleve.ashx',
    ajouterAbsence: '/pages/modules/absences/handlers/AjouterAbsence.ashx',
    modifierAbsence: '/pages/modules/absences/handlers/ModifierAbsence.ashx',
    supprimerAbsence: '/pages/modules/absences/handlers/SupprimerAbsence.ashx'
};

// ─────────────────────────────────────────────────────────────────────────────
// ÉTAT GLOBAL
// ─────────────────────────────────────────────────────────────────────────────
var absencesData = [];
var currentAbsenceId = null;

// ─────────────────────────────────────────────────────────────────────────────
// INITIALISATION
// ─────────────────────────────────────────────────────────────────────────────
function init() {
    console.log('[Absences] Initialisation...');
    loadAbsences();
    attachEventListeners();
}

function attachEventListeners() {
    var matriculeSelect = document.getElementById('absenceMatricule');
    if (matriculeSelect) {
        matriculeSelect.addEventListener('change', onMatriculeChange);
    }

    var typeSelect = document.getElementById('absenceType');
    if (typeSelect) {
        typeSelect.addEventListener('change', onTypeChange);
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// CHARGEMENT DES DONNÉES
// ─────────────────────────────────────────────────────────────────────────────
async function loadAbsences() {
    if (typeof window.showSpinner === 'function') window.showSpinner();

    try {
        var response = await fetch(API.getAbsences);

        if (!response.ok) throw new Error('Erreur HTTP : ' + response.status);

        var result = await response.json();

        if (result.success) {
            absencesData = result.data || [];
            renderAbsencesTable(absencesData);
            updateAbsenceStats(absencesData);
            loadElevesSelect();
        } else {
            console.error('Erreur serveur SQL :', result.message);
            if (typeof Swal !== 'undefined') {
                Swal.fire('Erreur SQL', result.message, 'error');
            }
        }
    } catch (error) {
        console.error('Erreur de connexion :', error);
        if (typeof Swal !== 'undefined') {
            Swal.fire('Erreur', 'Impossible de charger les absences', 'error');
        }
    } finally {
        if (typeof window.hideSpinner === 'function') window.hideSpinner();
    }
}

async function loadElevesSelect() {
    var select = document.getElementById('absenceMatricule');
    if (!select) return;

    try {
        var response = await fetch(API.getEleves);
        if (!response.ok) throw new Error('Erreur HTTP: ' + response.status);
        
        var result = await response.json();

        select.innerHTML = '<option value="">Sélectionner un élève</option>';
        
        if (result.success && result.Eleves && Array.isArray(result.Eleves) && result.Eleves.length > 0) {
            result.Eleves.forEach(function(eleve) {
                var option = document.createElement('option');
                option.value = eleve.MATRICULE;
                var nomComplet = (eleve.NOM || '') + ' ' + (eleve.PRENOM || '');
                option.textContent = option.value + ' - ' + nomComplet;
                option.dataset.nom = nomComplet;
                option.dataset.classe = eleve.CLASSE_NOM || '';
                select.appendChild(option);
            });
            console.log('[Absences] Élèves chargés:', result.Eleves.length);
        } else {
            console.warn('[Absences] Aucun élève trouvé');
            select.innerHTML = '<option value="">Aucun élève disponible</option>';
        }
    } catch (error) {
        console.error('[Absences] Erreur chargement liste élèves:', error);
        select.innerHTML = '<option value="">Erreur chargement élèves</option>';
    }
}

function onMatriculeChange(event) {
    var select = event.target;
    var selectedOption = select.options[select.selectedIndex];
    
    var studentInput = document.getElementById('absenceStudent');
    var classeInput = document.getElementById('absenceClasse');
    
    if (studentInput && selectedOption) {
        studentInput.value = selectedOption.dataset.nom || '';
    }
    if (classeInput && selectedOption) {
        classeInput.value = selectedOption.dataset.classe || '';
    }
}

function onTypeChange(event) {
    var type = event.target.value;
    var timeInput = document.getElementById('absenceTime');
    var dateFInput = document.getElementById('absenceDateF');
    
    if (timeInput) {
        timeInput.style.display = 'block';
    }
    if (dateFInput) {
        dateFInput.disabled = (type === 'retard');
        if (type === 'retard') {
            var dateDebut = document.getElementById('absenceDateD');
            if (dateDebut && dateDebut.value) {
                dateFInput.value = dateDebut.value;
            }
        }
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// RENDU DU TABLEAU
// ─────────────────────────────────────────────────────────────────────────────
function renderAbsencesTable(data) {
    var tbody = document.getElementById('absencesTableBody');
    if (!tbody) return;

    if (!data || data.length === 0) {
        tbody.innerHTML = '<tr><td colspan="11" style="text-align:center;padding:40px;">Aucune absence ou retard enregistré</td></tr>';
        return;
    }

    tbody.innerHTML = '';

    data.forEach(function(abs) {
        var row = tbody.insertRow();

        var typeBadge = getGenericBadge(abs.TYPE || 'Absence', abs.TYPE === 'Retard' ? 'warning' : 'secondary');
        var justifieBadge = getJustifieBadge(abs.JUSTIF);
        var commentTronque = truncateCommentaires(abs.COMMENTAIRES);

        var btnJustifier = '';
        if (abs.JUSTIF === false || abs.JUSTIF === 0 || abs.JUSTIF === 'False') {
            btnJustifier = '<button type="button" class="btn btn-sm btn-success" style="margin:0 2px" onclick="window.absencesManager.openJustifyModal(\'' + abs.ID + '\')" title="Justifier"><i class="fas fa-check"></i></button>';
        }

        row.innerHTML =
            '<td class="text-center">' + escHtml(abs.ANNEE_TEXTE || '-') + '</td>' +
            '<td class="text-center">' + getMatriculeBadge(abs.MATRICULE) + '</td>' +
            '<td class="text-center">' + getNomBadge(abs.NOM) + '</td>' +
            '<td class="text-center">' + getClasseBadge(abs.CLASSE_NOM || '-') + '</td>' +
            '<td class="text-center">' + typeBadge + '</td>' +
            '<td class="text-center">' + escHtml(formatDate(abs.DATE_DEBUT)) + '</td>' +
            '<td class="text-center">' + escHtml(formatDate(abs.DATE_FIN)) + '</td>' +
            '<td class="text-center"><strong style="color:#007bff;">' + escHtml(abs.DUREE || '-') + '</strong></td>' +
            '<td class="text-center">' + justifieBadge + '</td>' +
            '<td title="' + escHtml(abs.COMMENTAIRES || '') + '"><small>' + escHtml(commentTronque) + '</small></td>' +
            '<td>' +
                '<div class="btn-group" style="display:flex;gap:4px;justify-content:center;">' +
                    '<button type="button" class="btn btn-sm btn-primary" onclick="window.absencesManager.editAbsence(\'' + abs.ID + '\')" title="Modifier"><i class="fas fa-edit"></i></button>' +
                    '<button type="button" class="btn btn-sm btn-danger" onclick="window.absencesManager.supprimerAbsence(\'' + abs.ID + '\')" title="Supprimer"><i class="fas fa-trash"></i></button>' +
                    btnJustifier +
                '</div>' +
            '</td>';
    });
}

// ─────────────────────────────────────────────────────────────────────────────
// FONCTIONS DE BADGES
// ─────────────────────────────────────────────────────────────────────────────
function getNomBadge(nom) {
    return '<span style="color:#212529;font-weight:700;">' + escHtml(nom || '-') + '</span>';
}

function getMatriculeBadge(matricule) {
    return '<span style="background:#f1f3f5;color:#212529;padding:4px 12px;border-radius:6px;font-size:12px;font-weight:700;border:1px solid #dee2e6;display:inline-block;text-align:center">' + escHtml(matricule || '-') + '</span>';
}

function getClasseBadge(classeNom) {
    return '<span style="background:#fff;color:#007bff;padding:4px 12px;border-radius:20px;font-size:11px;font-weight:700;border:1px solid #007bff;white-space:nowrap;"><i class="fas fa-folder" style="margin-right:5px;font-size:10px;"></i>' + escHtml(classeNom) + '</span>';
}

function getJustifieBadge(justif) {
    var isJustified = (justif === true || justif === 1 || justif === 'True' || justif === 'true');
    var color = isJustified ? '#28a745' : '#dc3545';
    var text = isJustified ? 'Oui' : 'Non';
    
    return '<div style="text-align:center;width:100%;"><span style="background:' + color + ';padding:4px 10px;border-radius:20px;color:white;font-size:11px;font-weight:700;display:inline-block;min-width:50px;">' + text + '</span></div>';
}

function getGenericBadge(text, type) {
    var bgColor = (type === 'warning') ? '#ffc107' : '#6c757d';
    var textColor = (type === 'warning') ? '#212529' : 'white';
    return '<span style="background:' + bgColor + ';color:' + textColor + ';padding:3px 8px;border-radius:6px;font-size:11px;font-weight:600;text-transform:uppercase;">' + escHtml(text) + '</span>';
}

// ─────────────────────────────────────────────────────────────────────────────
// STATISTIQUES
// ─────────────────────────────────────────────────────────────────────────────
function updateAbsenceStats(data) {
    if (!data || !Array.isArray(data)) {
        setDefaultStats();
        return;
    }

    var totalAbsences = data.filter(function(a) {
        var type = (a.TYPE || '').toLowerCase();
        return type === 'absence';
    }).length;

    var totalRetards = data.filter(function(a) {
        var type = (a.TYPE || '').toLowerCase();
        return type === 'retard';
    }).length;

    var totalCritiques = data.filter(function(a) {
        return (a.JUSTIF === false || a.JUSTIF === 0 || a.JUSTIF === 'False' || a.JUSTIF === 'false');
    }).length;

    updateStatsDisplay(totalAbsences, totalRetards, totalCritiques);
}

function setDefaultStats() {
    updateStatsDisplay(0, 0, 0);
}

function updateStatsDisplay(absences, retards, critiques) {
    var elAbs = document.getElementById('totalAbsencesVal');
    var elRet = document.getElementById('totalRetardsVal');
    var elCri = document.getElementById('totalCritiquesVal');

    if (elAbs) elAbs.textContent = absences;
    if (elRet) elRet.textContent = retards;
    if (elCri) elCri.textContent = critiques;
}

// ─────────────────────────────────────────────────────────────────────────────
// MODALS - SIGNALER
// ─────────────────────────────────────────────────────────────────────────────
function openSignalModal() {
    var modal = document.getElementById('signalAbsenceModal');
    if (modal) {
        resetSignalForm();
        modal.style.display = 'flex';
    }
}

function closeSignalModal() {
    var modal = document.getElementById('signalAbsenceModal');
    if (modal) modal.style.display = 'none';
}

function resetSignalForm() {
    var select = document.getElementById('absenceMatricule');
    if (select) select.value = '';
    
    var studentInput = document.getElementById('absenceStudent');
    if (studentInput) studentInput.value = '';
    
    var classeInput = document.getElementById('absenceClasse');
    if (classeInput) classeInput.value = '';
    
    var typeSelect = document.getElementById('absenceType');
    if (typeSelect) typeSelect.value = 'absence';
    
    var dateD = document.getElementById('absenceDateD');
    if (dateD) dateD.value = new Date().toISOString().split('T')[0];
    
    var dateF = document.getElementById('absenceDateF');
    if (dateF) {
        dateF.value = new Date().toISOString().split('T')[0];
        dateF.disabled = false;
    }
    
    var timeInput = document.getElementById('absenceTime');
    if (timeInput) timeInput.value = '';
    
    var duration = document.getElementById('absenceDuration');
    if (duration) duration.value = '1';
    
    var reason = document.getElementById('absenceReason');
    if (reason) reason.value = '';
    
    var justified = document.getElementById('absenceJustified');
    if (justified) justified.value = 'non';
}

async function saveAbsence() {
    var matricule = document.getElementById('absenceMatricule')?.value;
    var type = document.getElementById('absenceType')?.value;
    var dateDebut = document.getElementById('absenceDateD')?.value;
    var dateFin = document.getElementById('absenceDateF')?.value;
    var duree = document.getElementById('absenceDuration')?.value;
    var motif = document.getElementById('absenceReason')?.value;
    var justified = document.getElementById('absenceJustified')?.value === 'oui';

    if (!matricule) {
        if (typeof Swal !== 'undefined') Swal.fire('Erreur', 'Veuillez sélectionner un élève', 'warning');
        return;
    }
    if (!dateDebut) {
        if (typeof Swal !== 'undefined') Swal.fire('Erreur', 'Veuillez saisir une date de début', 'warning');
        return;
    }

    var absenceData = {
        matricule: matricule,
        type: type,
        dateDebut: dateDebut,
        dateFin: type === 'retard' ? dateDebut : dateFin,
        duree: duree || (type === 'retard' ? '0.5' : '1'),
        motif: motif,
        justifie: justified
    };

    var url = currentAbsenceId ? API.modifierAbsence : API.ajouterAbsence;
    if (currentAbsenceId) {
        absenceData.id = currentAbsenceId;
    }

    try {
        if (typeof window.showSpinner === 'function') window.showSpinner();

        var response = await fetch(url, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(absenceData)
        });

        var result = await response.json();

        if (result.success) {
            closeSignalModal();
            if (typeof Swal !== 'undefined') Swal.fire('Succès', 'Absence enregistrée avec succès', 'success');
            
            if (typeof window.spaInvalidate === 'function') {
                window.spaInvalidate();
            }
            loadAbsences();
        } else {
            if (typeof Swal !== 'undefined') Swal.fire('Erreur', result.message || 'Erreur lors de l\'enregistrement', 'error');
        }
    } catch (error) {
        console.error('Erreur:', error);
        if (typeof Swal !== 'undefined') Swal.fire('Erreur', 'Erreur de connexion au serveur', 'error');
    } finally {
        if (typeof window.hideSpinner === 'function') window.hideSpinner();
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// MODALS - JUSTIFIER
// ─────────────────────────────────────────────────────────────────────────────
function openJustifyModal(id) {
    currentAbsenceId = id;
    var abs = absencesData.find(function(a) { return a.ID === id; });
    if (!abs) return;

    var nameDisplay = document.getElementById('justifyStudentName');
    if (nameDisplay) nameDisplay.textContent = abs.NOM || '';

    var dateInput = document.getElementById('justifyDate');
    if (dateInput) dateInput.value = new Date().toISOString().split('T')[0];

    var reasonInput = document.getElementById('justifyReason');
    if (reasonInput) reasonInput.value = '';

    var modal = document.getElementById('justifyModal');
    if (modal) modal.style.display = 'flex';
}

function closeJustifyModal() {
    var modal = document.getElementById('justifyModal');
    if (modal) modal.style.display = 'none';
    currentAbsenceId = null;
}

async function confirmJustify() {
    if (!currentAbsenceId) return;

    var date = document.getElementById('justifyDate')?.value;
    var reason = document.getElementById('justifyReason')?.value;

    try {
        if (typeof window.showSpinner === 'function') window.showSpinner();

        var response = await fetch(API.modifierAbsence, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({
                id: currentAbsenceId,
                date: date,
                reason: reason,
                justifie: true
            })
        });

        var result = await response.json();

        if (result.success) {
            closeJustifyModal();
            if (typeof Swal !== 'undefined') Swal.fire('Succès', 'Absence justifiée avec succès', 'success');
            
            if (typeof window.spaInvalidate === 'function') {
                window.spaInvalidate();
            }
            loadAbsences();
        } else {
            if (typeof Swal !== 'undefined') Swal.fire('Erreur', result.message || 'Erreur lors de la justification', 'error');
        }
    } catch (error) {
        console.error('Erreur:', error);
        if (typeof Swal !== 'undefined') Swal.fire('Erreur', 'Erreur de connexion au serveur', 'error');
    } finally {
        if (typeof window.hideSpinner === 'function') window.hideSpinner();
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// ACTIONS SUR LES ABSENCES
// ─────────────────────────────────────────────────────────────────────────────
function editAbsence(id) {
    var abs = absencesData.find(function(a) { return a.ID === id; });
    if (!abs) return;

    currentAbsenceId = id;
    openSignalModal();
    
    setTimeout(function() {
        var select = document.getElementById('absenceMatricule');
        if (select) select.value = abs.MATRICULE;
        
        if (select) {
            var event = new Event('change');
            select.dispatchEvent(event);
        }
        
        var typeSelect = document.getElementById('absenceType');
        if (typeSelect) typeSelect.value = (abs.TYPE || '').toLowerCase();
        
        var dateD = document.getElementById('absenceDateD');
        if (dateD) dateD.value = abs.DATE_DEBUT;
        
        var dateF = document.getElementById('absenceDateF');
        if (dateF) dateF.value = abs.DATE_FIN;
        
        var duration = document.getElementById('absenceDuration');
        if (duration) duration.value = abs.DUREE || '';
        
        var reason = document.getElementById('absenceReason');
        if (reason) reason.value = abs.COMMENTAIRES || '';
        
        var justified = document.getElementById('absenceJustified');
        if (justified) justified.value = (abs.JUSTIF === true || abs.JUSTIF === 1 || abs.JUSTIF === 'True') ? 'oui' : 'non';
        
        if (typeSelect) {
            var typeEvent = new Event('change');
            typeSelect.dispatchEvent(typeEvent);
        }
    }, 100);
}

function supprimerAbsence(id) {
    if (typeof Swal !== 'undefined') {
        Swal.fire({
            title: 'Confirmation',
            text: 'Voulez-vous vraiment supprimer cette absence ?',
            icon: 'warning',
            showCancelButton: true,
            confirmButtonColor: '#d33',
            confirmButtonText: 'Oui, supprimer',
            cancelButtonText: 'Annuler'
        }).then(async function(result) {
            if (result.isConfirmed) {
                try {
                    if (typeof window.showSpinner === 'function') window.showSpinner();

                    var response = await fetch(API.supprimerAbsence, {
                        method: 'POST',
                        headers: { 'Content-Type': 'application/json' },
                        body: JSON.stringify({ id: id })
                    });

                    var deleteResult = await response.json();

                    if (deleteResult.success) {
                        if (typeof Swal !== 'undefined') Swal.fire('Supprimé', 'Absence supprimée avec succès', 'success');
                        if (typeof window.spaInvalidate === 'function') {
                            window.spaInvalidate();
                        }
                        loadAbsences();
                    } else {
                        if (typeof Swal !== 'undefined') Swal.fire('Erreur', deleteResult.message || 'Erreur lors de la suppression', 'error');
                    }
                } catch (error) {
                    console.error('Erreur:', error);
                    if (typeof Swal !== 'undefined') Swal.fire('Erreur', 'Erreur de connexion au serveur', 'error');
                } finally {
                    if (typeof window.hideSpinner === 'function') window.hideSpinner();
                }
            }
        });
    } else {
        if (confirm('Voulez-vous supprimer cette absence ?')) {
            console.log('ID à supprimer :', id);
        }
    }
}

// ─────────────────────────────────────────────────────────────────────────────
// UTILITAIRES
// ─────────────────────────────────────────────────────────────────────────────
function formatDate(dateStr) {
    if (!dateStr) return '-';
    try {
        var date = new Date(dateStr);
        if (isNaN(date.getTime())) return dateStr;
        return date.toLocaleDateString('fr-FR');
    } catch(e) {
        return dateStr;
    }
}

function truncateCommentaires(text) {
    if (!text) return '-';
    if (text.length > 19) return text.substring(0, 19) + '...';
    return text;
}

function escHtml(str) {
    if (!str) return '';
    return String(str)
        .replace(/&/g, '&amp;')
        .replace(/</g, '&lt;')
        .replace(/>/g, '&gt;')
        .replace(/"/g, '&quot;');
}

// ─────────────────────────────────────────────────────────────────────────────
// API PUBLIQUE
// ─────────────────────────────────────────────────────────────────────────────
var AbsencesManager = {
    init: init,
    openSignalModal: openSignalModal,
    closeSignalModal: closeSignalModal,
    saveAbsence: saveAbsence,
    openJustifyModal: openJustifyModal,
    closeJustifyModal: closeJustifyModal,
    confirmJustify: confirmJustify,
    editAbsence: editAbsence,
    supprimerAbsence: supprimerAbsence
};

// Exposer globalement
window.absencesManager = AbsencesManager;

// Initialisation
if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', init);
} else {
    init();
}