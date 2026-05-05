let myServerId = null;
let currentHand = [];
let isMyTurn = false;
let pendingCardIndex = null;

const colorsHex = ['#E52521', '#F8DA1C', '#47B04A', '#0087CE', '#FFFFFF'];

function getBackgroundPosition(card) {
    if (card.color === 'back') return '';
    const x = (card.col / 13) * 100;
    const y = (card.row / 7) * 100;
    return `${x}% ${y}%`;
}

function createCardElement(card, index = null) {
    const el = document.createElement('div');
    el.className = 'card';
    el.style.backgroundPosition = getBackgroundPosition(card);
    
    if (index !== null) {
        el.dataset.index = index;
        el.onclick = () => onCardClick(index, card);
    }
    return el;
}

window.addEventListener('message', function(event) {
    const data = event.data;

    if (data.action === 'showLobby') {
        $('#app').show();
        $('#lobby-screen').show();
        $('#game-screen').hide();
        updateLobby(data.players);
    } 
    else if (data.action === 'updateLobby') {
        updateLobby(data.players);
    }
    else if (data.action === 'startGame') {
        $('#lobby-screen').hide();
        $('#game-screen').show();
        myServerId = data.myServerId;
        updateGameState(data);
    }
    else if (data.action === 'updateGame') {
        updateGameState(data);
    }
    else if (data.action === 'updateHand') {
        currentHand = data.hand;
        renderHand();
    }
    else if (data.action === 'gameEnded') {
        alert("La partie est terminée ! Gagnant : Joueur " + data.winner);
        $('#app').hide();
        $.post('https://bd_uno/leaveTable', JSON.stringify({}));
    }
});

function updateLobby(players) {
    const list = $('#player-list');
    list.empty();
    players.forEach(p => {
        list.append(`<li><i class="fas fa-user"></i> Joueur ID: ${p}</li>`);
    });
}

function updateGameState(data) {

    isMyTurn = (data.turn === myServerId);
    $('#turn-indicator span').text(isMyTurn ? "VOUS" : "Joueur " + data.turn);
    $('#turn-indicator span').css('color', isMyTurn ? '#47B04A' : '#F0F0F0');


    let colorIndex = data.activeColor;
    if (colorIndex === 'wild') colorIndex = 4;
    $('.color-box').css('background', colorsHex[colorIndex]);


    if (data.discardPile && data.discardPile.length > 0) {
        const topCard = data.discardPile[data.discardPile.length - 1];
        const el = $('#discard-pile');
        el.css('background-position', getBackgroundPosition(topCard));
        el.css('--rot', Math.floor(Math.random() * 30 - 15));
    }
}

function renderHand() {
    const handDiv = $('#my-hand');
    handDiv.empty();
    currentHand.forEach((card, i) => {
        handDiv.append(createCardElement(card, i + 1));
    });
}

function onCardClick(index, card) {
    if (!isMyTurn) return;

    if (card.type === 'wild' || card.type === 'wild4') {
        pendingCardIndex = index;
        $('#color-picker').show();
    } else {
        playCard(index, null);
    }
}

function playCard(index, newColor) {
    $.post('https://bd_uno/playCard', JSON.stringify({
        index: index,
        newColor: newColor
    }));
}


$(document).ready(function() {
    $('#btn-start').click(function() {
        $.post('https://bd_uno/startGame', JSON.stringify({}));
    });

    $('#btn-leave-lobby, #btn-leave-game').click(function() {
        $('#app').hide();
        $.post('https://bd_uno/leaveTable', JSON.stringify({}));
    });

    $('#draw-deck').click(function() {
        if (!isMyTurn) return;
        $.post('https://bd_uno/drawCard', JSON.stringify({}));
    });

    $('.color-btn').click(function() {
        const color = parseInt($(this).data('color'));
        $('#color-picker').hide();
        playCard(pendingCardIndex, color);
        pendingCardIndex = null;
    });


    $(document).keyup(function(e) {
        if (e.key === "Escape") {
            if ($('#app').is(':visible')) {
                $('#app').hide();
                $.post('https://bd_uno/leaveTable', JSON.stringify({}));
            }
        }
    });
});
