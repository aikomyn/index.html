<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width,initial-scale=1" />
  <title>Jeopardy-style Trivia Game</title>
  <style>
    :root{--bg:#0b1220;--card:#0f1724;--accent:#0ea5a4;--text:#e6eef6}
    html,body{height:100%;margin:0;font-family:Inter, system-ui, -apple-system, 'Segoe UI', Roboto, 'Helvetica Neue', Arial;color:var(--text);background:linear-gradient(180deg,#071026 0%, #08142a 100%);}
    .wrap{max-width:980px;margin:28px auto;padding:18px}
    h1{margin:0 0 12px;font-size:24px}
    p.lead{margin:0 0 18px;color:#b7c6d6}
    .board{display:grid;grid-template-columns:repeat(4,1fr);gap:12px}
    .category{background:var(--card);padding:12px;border-radius:8px;text-align:center;font-weight:700}
    .row{display:grid;grid-template-columns:repeat(4,1fr);gap:12px;margin-top:8px}
    .card{background:linear-gradient(180deg,#0b2330,#07202a);height:86px;border-radius:8px;display:flex;align-items:center;justify-content:center;font-size:20px;font-weight:700;cursor:pointer;box-shadow:0 6px 18px rgba(0,0,0,0.5);transition:transform .12s ease,opacity .12s}
    .card:active{transform:translateY(2px)}
    .card.used{opacity:.35;cursor:not-allowed}
    .controls{display:flex;gap:12px;align-items:center;margin:14px 0}
    .score{background:rgba(255,255,255,0.03);padding:10px 14px;border-radius:8px;font-weight:700}
    .btn{background:var(--accent);color:#042024;padding:8px 12px;border-radius:8px;border:none;font-weight:700;cursor:pointer}
    /* modal */
    .modal-backdrop{position:fixed;inset:0;background:rgba(2,6,23,0.7);display:flex;align-items:center;justify-content:center;z-index:40}
    .modal{background:#071627;padding:18px;border-radius:10px;max-width:760px;width:96%;box-shadow:0 10px 40px rgba(0,0,0,0.6)}
    .modal h2{margin:0 0 8px}
    .question-text{margin:10px 0 16px;font-size:18px}
    .options{display:flex;flex-direction:column;gap:8px}
    .option{background:rgba(255,255,255,0.03);padding:10px;border-radius:8px;cursor:pointer}
    .option.correct{outline:3px solid rgba(16,185,129,0.25)}
    .option.wrong{outline:3px solid rgba(239,68,68,0.18)}
    .footer{display:flex;justify-content:space-between;align-items:center;margin-top:12px}
    .small{font-size:13px;color:#9fb2c8}
    /* responsive */
    @media (max-width:720px){.board{grid-template-columns:repeat(2,1fr)}.row{grid-template-columns:repeat(2,1fr)} }
  </style>
</head>
<body>
  <div class="wrap">
    <h1>Jeopardy-style Trivia Game</h1>
    <p class="lead">Click a point-card to reveal a question. Answer correctly to earn the points. Cards: 10 / 20 / 30 / 40. (Sample questions included.)</p>

    <div class="controls">
      <div class="score">Total score: <span id="score">0</span></div>
      <button id="reset" class="btn">Reset game</button>
      <div style="flex:1"></div>
      <div class="small">Tip: play solo or with friends — keep turns and add scores manually for each player.</div>
    </div>

    <div class="board" id="board">
      <div class="category">General</div>
      <div class="category">Science</div>
      <div class="category">History</div>
      <div class="category">Tech</div>

      <!-- row of cards -->
      <div class="row">
        <div class="card" data-value="10" data-id="g-10">10</div>
        <div class="card" data-value="10" data-id="s-10">10</div>
        <div class="card" data-value="10" data-id="h-10">10</div>
        <div class="card" data-value="10" data-id="t-10">10</div>
      </div>

      <div class="row">
        <div class="card" data-value="20" data-id="g-20">20</div>
        <div class="card" data-value="20" data-id="s-20">20</div>
        <div class="card" data-value="20" data-id="h-20">20</div>
        <div class="card" data-value="20" data-id="t-20">20</div>
      </div>

      <div class="row">
        <div class="card" data-value="30" data-id="g-30">30</div>
        <div class="card" data-value="30" data-id="s-30">30</div>
        <div class="card" data-value="30" data-id="h-30">30</div>
        <div class="card" data-value="30" data-id="t-30">30</div>
      </div>

      <div class="row">
        <div class="card" data-value="40" data-id="g-40">40</div>
        <div class="card" data-value="40" data-id="s-40">40</div>
        <div class="card" data-value="40" data-id="h-40">40</div>
        <div class="card" data-value="40" data-id="t-40">40</div>
      </div>
    </div>
  </div>

  <!-- modal template -->
  <template id="modal-tpl">
    <div class="modal-backdrop">
      <div class="modal" role="dialog" aria-modal="true">
        <h2 id="q-title">Question</h2>
        <div class="question-text" id="q-text"></div>
        <div class="options" id="q-options"></div>
        <div class="footer">
          <div class="small" id="q-value"></div>
          <div>
            <button id="close-btn" class="btn">Close</button>
          </div>
        </div>
      </div>
    </div>
  </template>

  <script>
    // Questions dataset (sample). You can edit or replace these questions.
    const QUESTIONS = {
      'g-10': {value:10, text:'What is the capital of France?', type:'mcq', options:['Paris','Berlin','Rome','Madrid'], answer:0},
      's-10': {value:10, text:'What gas do plants primarily absorb for photosynthesis?', type:'mcq', options:['Oxygen','Carbon dioxide','Nitrogen','Hydrogen'], answer:1},
      'h-10': {value:10, text:'In which year did World War II end (Europe)?', type:'text', answer:'1945'},
      't-10': {value:10, text:'What does "CPU" stand for?', type:'mcq', options:['Central Processing Unit','Computer Primary Unit','Central Power Unit','Core Processing Unit'], answer:0},

      'g-20': {value:20, text:'Which language has the most native speakers worldwide?', type:'mcq', options:['English','Mandarin Chinese','Spanish','Hindi'], answer:1},
      's-20': {value:20, text:'What is H2O more commonly known as?', type:'text', answer:'water'},
      'h-20': {value:20, text:'Who was the first President of the United States?', type:'mcq', options:['Abraham Lincoln','George Washington','John Adams','Thomas Jefferson'], answer:1},
      't-20': {value:20, text:'Which company developed the Java programming language?', type:'mcq', options:['Sun Microsystems','Microsoft','IBM','Oracle'], answer:0},

      'g-30': {value:30, text:'Which planet is known as the Red Planet?', type:'mcq', options:['Venus','Mars','Jupiter','Saturn'], answer:1},
      's-30': {value:30, text:'What particle has a negative charge?', type:'mcq', options:['Proton','Electron','Neutron','Photon'], answer:1},
      'h-30': {value:30, text:'The ancient city of Rome was founded on which river?', type:'text', answer:'tiber'},
      't-30': {value:30, text:'What does "HTTP" stand for?', type:'text', answer:'hypertext transfer protocol'},

      'g-40': {value:40, text:'Who wrote the play "Romeo and Juliet"?', type:'text', answer:'william shakespeare'},
      's-40': {value:40, text:'What is the chemical symbol for gold?', type:'mcq', options:['Au','Ag','Gd','Go'], answer:0},
      'h-40': {value:40, text:'Which empire was ruled by Genghis Khan?', type:'text', answer:'mongol empire'},
      't-40': {value:40, text:'Which company created the first iPhone?', type:'mcq', options:['Samsung','Apple','Nokia','BlackBerry'], answer:1}
    };

    let score = 0;

    const board = document.getElementById('board');
    const scoreEl = document.getElementById('score');
    const resetBtn = document.getElementById('reset');

    function openQuestion(id){
      const data = QUESTIONS[id];
      if(!data) return alert('Question not found.');

      // mark card used
      const card = board.querySelector(`.card[data-id="${id}"]`);
      if(card.classList.contains('used')) return; // already used

      // create modal
      const tpl = document.getElementById('modal-tpl');
      const node = tpl.content.cloneNode(true);
      const backdrop = node.querySelector('.modal-backdrop');
      node.getElementById('q-title').textContent = `${data.value} points`;
      node.getElementById('q-text').textContent = data.text;
      node.getElementById('q-value').textContent = `Value: ${data.value}`;
      const optionsBox = node.getElementById('q-options');

      if(data.type === 'mcq'){
        data.options.forEach((opt, idx)=>{
          const btn = document.createElement('div');
          btn.className = 'option';
          btn.tabIndex = 0;
          btn.textContent = opt;
          btn.addEventListener('click', ()=> handleAnswer(id, idx, btn, backdrop));
          optionsBox.appendChild(btn);
        });
      } else if(data.type === 'text'){
        const input = document.createElement('input');
        input.type = 'text';
        input.placeholder = 'Type your answer and press Enter or Submit';
        input.style.padding = '10px';
        input.style.borderRadius = '8px';
        input.style.border = '1px solid rgba(255,255,255,0.06)';
        input.style.background = 'rgba(255,255,255,0.02)';
        input.style.color = 'inherit';
        input.addEventListener('keydown', (e)=>{ if(e.key === 'Enter') submitText(); });

        const submit = document.createElement('button');
        submit.className = 'btn';
        submit.textContent = 'Submit';
        submit.style.marginTop = '8px';
        function submitText(){ handleAnswerText(id, input.value, backdrop); }
        submit.addEventListener('click', submitText);

        optionsBox.appendChild(input);
        optionsBox.appendChild(submit);
      }

      // close button
      const closeBtn = node.getElementById('close-btn');
      closeBtn.addEventListener('click', ()=>{ document.body.removeChild(backdrop); });

      document.body.appendChild(backdrop);
      // mark used regardless of correct/incorrect to avoid repeat
      card.classList.add('used');
    }

    function handleAnswer(id, chosenIdx, btn, backdrop){
      const q = QUESTIONS[id];
      const correctIdx = q.answer;
      const opts = backdrop.querySelectorAll('.option');
      opts.forEach((o, i)=>{
        if(i===correctIdx) o.classList.add('correct');
        if(i===chosenIdx && i!==correctIdx) o.classList.add('wrong');
        o.style.pointerEvents = 'none';
      });

      if(chosenIdx === correctIdx){
        score += q.value; scoreEl.textContent = score;
      } else {
        score -= Math.floor(q.value/2); scoreEl.textContent = score;
      }

      // auto-close after a short delay
      setTimeout(()=>{ if(document.body.contains(backdrop)) document.body.removeChild(backdrop); }, 1200);
    }

    function handleAnswerText(id, text, backdrop){
      const q = QUESTIONS[id];
      const normalized = String(text||'').trim().toLowerCase();
      const correct = String(q.answer).trim().toLowerCase();
      const opts = backdrop.querySelectorAll('.option');

      // create feedback element
      const feedback = document.createElement('div');
      feedback.className = 'small';
      feedback.style.marginTop = '10px';
      if(normalized === correct){
        feedback.textContent = 'Correct!';
        score += q.value; scoreEl.textContent = score;
      } else {
        feedback.textContent = `Wrong — correct: ${q.answer}`;
        score -= Math.floor(q.value/2); scoreEl.textContent = score;
      }
      backdrop.querySelector('.modal').appendChild(feedback);

      // disable inputs
      const inputs = backdrop.querySelectorAll('input, button');
      inputs.forEach(i=>i.disabled=true);

      setTimeout(()=>{ if(document.body.contains(backdrop)) document.body.removeChild(backdrop); }, 1400);
    }

    // attach click handlers to cards
    document.querySelectorAll('.card').forEach(card=>{
      card.addEventListener('click', ()=>{
        const id = card.dataset.id;
        openQuestion(id);
      });
    });

    resetBtn.addEventListener('click', ()=>{
      // reset score and available cards
      score = 0; scoreEl.textContent = score;
      document.querySelectorAll('.card.used').forEach(c=>c.classList.remove('used'));
    });

    // keyboard: ESC to close modals
    document.addEventListener('keydown', (e)=>{
      if(e.key === 'Escape'){
        document.querySelectorAll('.modal-backdrop').forEach(b=>{ if(document.body.contains(b)) document.body.removeChild(b); });
      }
    });
  </script>
</body>
</html>
