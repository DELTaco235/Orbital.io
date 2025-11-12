<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
    <title>Orbital.io - Circular Battle Arena</title>
    <script src="https://cdn.tailwindcss.com"></script>
    <style>
        @import url('https://fonts.googleapis.com/css2?family=Nunito:wght@400;700;900&display=swap');
        
        body {
            margin: 0;
            overflow: hidden;
            font-family: 'Nunito', sans-serif;
            background-color: #1a1a2e;
            touch-action: none; /* Prevent scrolling on mobile */
        }

        canvas {
            display: block;
        }

        #ui-layer {
            position: absolute;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            pointer-events: none;
        }

        /* Allow interaction with specific UI elements */
        .interactive {
            pointer-events: auto;
        }

        .blob-shadow {
            box-shadow: 0 4px 6px -1px rgba(0, 0, 0, 0.1), 0 2px 4px -1px rgba(0, 0, 0, 0.06);
        }

        /* Custom Scrollbar for Leaderboard */
        ::-webkit-scrollbar {
            width: 6px;
        }
        ::-webkit-scrollbar-track {
            background: rgba(0,0,0,0.1); 
        }
        ::-webkit-scrollbar-thumb {
            background: rgba(255,255,255,0.3); 
            border-radius: 3px;
        }

        .hidden { display: none !important; }
        
        /* Animation for powerup notification */
        @keyframes popup {
            0% { transform: scale(0); opacity: 0; }
            50% { transform: scale(1.2); opacity: 1; }
            100% { transform: scale(1); opacity: 0; }
        }
        .powerup-text {
            animation: popup 2s ease-out forwards;
        }
    </style>
</head>
<body>

    <!-- Game Canvas -->
    <canvas id="gameCanvas"></canvas>

    <!-- UI Layer -->
    <div id="ui-layer" class="flex flex-col justify-between p-4">
        
        <!-- Leaderboard -->
        <div id="leaderboard" class="hidden absolute top-4 right-4 w-48 bg-black/50 backdrop-blur-md rounded-lg p-3 text-white border border-white/10 interactive">
            <h3 class="text-center font-black text-yellow-400 tracking-wider border-b border-white/20 pb-2 mb-2">TOP ORBITS</h3>
            <ol id="leaderboard-list" class="list-decimal list-inside text-sm font-bold space-y-1">
                <!-- Populated by JS -->
            </ol>
            <div id="stats" class="mt-3 pt-2 border-t border-white/20 text-xs text-gray-300 flex justify-between">
                <span>Mass: <span id="score-display">0</span></span>
                <span>Rank: <span id="rank-display">-</span></span>
            </div>
        </div>

        <!-- Powerup Indicator -->
        <div id="notification-area" class="absolute top-1/4 left-1/2 transform -translate-x-1/2 pointer-events-none"></div>

        <!-- Startup Screen -->
        <div id="start-screen" class="absolute inset-0 flex items-center justify-center bg-slate-900/90 backdrop-blur-sm interactive z-50 transition-opacity duration-500">
            <div class="bg-white rounded-2xl p-8 max-w-md w-full shadow-2xl transform scale-100 transition-transform">
                <div class="text-center mb-6">
                    <h1 class="text-5xl font-black text-indigo-600 mb-2 tracking-tighter">ORBITAL<span class="text-pink-500">.IO</span></h1>
                    <p class="text-gray-500 font-bold">Eat. Grow. Dominate the Circle.</p>
                </div>

                <div class="space-y-4">
                    <div class="flex gap-2">
                        <div class="flex-grow">
                            <label class="block text-xs font-bold text-gray-400 uppercase mb-1">Username</label>
                            <input type="text" id="username-input" placeholder="Enter name..." maxlength="12" 
                                class="w-full bg-gray-100 border-2 border-transparent focus:border-indigo-500 focus:bg-white rounded-xl px-4 py-3 font-bold text-gray-800 outline-none transition-all"
                                value="Player 1">
                        </div>
                        <div class="w-1/3">
                            <label class="block text-xs font-bold text-gray-400 uppercase mb-1">Server Code</label>
                            <input type="text" id="server-code" placeholder="#1234" maxlength="6" 
                                class="w-full bg-gray-100 border-2 border-transparent focus:border-pink-500 focus:bg-white rounded-xl px-4 py-3 font-bold text-gray-800 outline-none transition-all"
                                value="">
                        </div>
                    </div>

                    <div>
                        <label class="block text-xs font-bold text-gray-400 uppercase mb-1">Game Mode</label>
                        <div class="grid grid-cols-3 gap-2">
                            <button class="mode-btn active ring-2 ring-indigo-500 bg-indigo-100 text-indigo-700 font-bold py-2 rounded-lg text-sm transition-all" data-mode="normal" onclick="selectMode(this, 'normal')">Normal</button>
                            <button class="mode-btn bg-gray-100 text-gray-600 font-bold py-2 rounded-lg text-sm hover:bg-gray-200 transition-all" data-mode="dark" onclick="selectMode(this, 'dark')">Neon</button>
                            <button class="mode-btn bg-gray-100 text-gray-600 font-bold py-2 rounded-lg text-sm hover:bg-gray-200 transition-all" data-mode="slippery" onclick="selectMode(this, 'slippery')">Ice</button>
                        </div>
                    </div>

                    <button id="play-btn" class="w-full bg-gradient-to-r from-indigo-600 to-pink-500 hover:from-indigo-700 hover:to-pink-600 text-white font-black py-4 rounded-xl text-xl shadow-lg transform hover:scale-[1.02] transition-all mt-4">
                        LAUNCH ORBIT
                    </button>
                </div>
                
                <div class="mt-6 text-center">
                     <p class="text-xs text-gray-400 font-semibold mb-2">Use Arrow Keys or WASD to move</p>
                    <div class="flex justify-center gap-4">
                        <span class="flex items-center text-xs text-gray-500"><span class="w-3 h-3 bg-yellow-400 rounded-full mr-1"></span> Speed</span>
                        <span class="flex items-center text-xs text-gray-500"><span class="w-3 h-3 bg-blue-400 rounded-full mr-1"></span> Shield</span>
                        <span class="flex items-center text-xs text-gray-500"><span class="w-3 h-3 bg-green-400 rounded-full mr-1"></span> Mass</span>
                    </div>
                </div>
            </div>
        </div>

        <!-- Game Over Screen -->
        <div id="game-over-screen" class="hidden absolute inset-0 flex items-center justify-center bg-black/80 backdrop-blur-sm interactive z-50">
            <div class="text-center">
                <h2 class="text-6xl font-black text-white mb-2">GAME OVER</h2>
                <p class="text-2xl text-gray-300 font-bold mb-6">Final Mass: <span id="final-score" class="text-yellow-400">0</span></p>
                <button onclick="resetGame()" class="bg-white text-black font-black py-3 px-8 rounded-full text-lg hover:bg-gray-200 transition-all shadow-lg">
                    Respawn
                </button>
            </div>
        </div>
    </div>

    <script>
        // --- Configuration ---
        const CONFIG = {
            mapRadius: 3000,
            initialMass: 20,
            foodCount: 800,
            botCount: 30,
            powerUpCount: 15,
            baseSpeed: 2.2,
            friction: 0.9,
            zoomSpeed: 0.1,
            names: [
                "ProGamer123", "xX_Slayer_Xx", "NoobMaster69", "LagMonster", "GhostRider",
                "ShadowNinja", "ViperStrike", "IceQueen", "FireLord", "ToxicAvenger",
                "PixelWarrior", "CyberPunk", "NeonLights", "DarkMatter", "SolarFlare",
                "LunarEclipse", "StarDust", "CometChaser", "GalaxyGuardian", "VoidWalker",
                "QuantumLeap", "ZeroGravity", "AstroBoy", "CosmicGirl", "SpaceCadet",
                "RocketMan", "AlienHunter", "UFO_Pilot", "MarsRover", "PlutoIsAPlanet",
                "BigBang", "BlackHole", "SuperNova", "Nebula", "Quasar",
                "Pulsar", "Magnetar", "GammaRay", "XRay", "Infrared",
                "Ultraviolet", "RadioWave", "Microwave", "VisibleLight", "Spectrum",
                "Prism", "Rainbow", "Cloud9", "StormChaser", "ThunderBolt",
                "Lightning", "Tornado", "Hurricane", "Typhoon", "Cyclone",
                "Blizzard", "Avalanche", "EarthQuake", "Volcano", "Tsunami",
                "Flood", "Drought", "Famine", "Plague", "Pestilence",
                "War", "Peace", "Love", "Hate", "Hope",
                "Despair", "Joy", "Sorrow", "Life", "Death",
                "Alpha", "Beta", "Gamma", "Delta", "Epsilon",
                "Zeta", "Eta", "Theta", "Iota", "Kappa",
                "Lambda", "Mu", "Nu", "Xi", "Omicron",
                "Pi", "Rho", "Sigma", "Tau", "Upsilon",
                "Phi", "Chi", "Psi", "Omega", "Infinity",
                "Eternity", "Destiny", "Fate", "Luck", "Karma",
                "Soul", "Spirit", "Mind", "Body", "Heart"
            ]
        };

        // --- Game State ---
        let canvas, ctx;
        let width, height;
        let camera = { x: 0, y: 0, zoom: 1 };
        let lastTime = 0;
        let gameMode = 'normal';
        let entities = {
            player: null,
            bots: [],
            food: [],
            powerUps: []
        };
        
        // Input State
        let keys = {
            ArrowUp: false, ArrowDown: false, ArrowLeft: false, ArrowRight: false,
            w: false, a: false, s: false, d: false,
            W: false, A: false, S: false, D: false
        };
        
        let isPlaying = false;
        
        // Pseudo-Random Number Generator for "Server Sync"
        let seed = 1;
        function seededRandom() {
            const x = Math.sin(seed++) * 10000;
            return x - Math.floor(x);
        }

        // --- Classes ---

        class Vector {
            constructor(x, y) { this.x = x; this.y = y; }
            add(v) { return new Vector(this.x + v.x, this.y + v.y); }
            sub(v) { return new Vector(this.x - v.x, this.y - v.y); }
            mult(n) { return new Vector(this.x * n, this.y * n); }
            mag() { return Math.sqrt(this.x * this.x + this.y * this.y); }
            normalize() {
                const m = this.mag();
                return m === 0 ? new Vector(0, 0) : new Vector(this.x / m, this.y / m);
            }
            dist(v) { return Math.sqrt((this.x - v.x) ** 2 + (this.y - v.y) ** 2); }
            limit(max) {
                if (this.mag() > max) return this.normalize().mult(max);
                return this;
            }
        }

        class Entity {
            constructor(x, y, mass, color) {
                this.pos = new Vector(x, y);
                this.mass = mass;
                this.color = color;
                this.radius = this.massToRadius(mass);
                this.markedForDeletion = false;
            }

            massToRadius(mass) {
                return Math.sqrt(mass / Math.PI) * 4; 
            }

            updateRadius() {
                this.radius = this.massToRadius(this.mass);
            }
        }

        class Blob extends Entity {
            constructor(x, y, mass, color, name, isBot = false) {
                super(x, y, mass, color);
                this.name = name;
                this.vel = new Vector(0, 0);
                this.isBot = isBot;
                
                this.speedBoost = 1;
                this.speedBoostTimer = 0;
                this.shield = false;
                this.shieldTimer = 0;
            }

            move(targetDir, mapRadius, frictionMode) {
                let dir = targetDir;
                
                // Speed calculation
                let speed = CONFIG.baseSpeed * Math.pow(this.radius, -0.4) * 10 * this.speedBoost;
                
                if (frictionMode === 'slippery') {
                    dir = dir.normalize().mult(0.5); 
                    this.vel = this.vel.add(dir);
                    this.vel = this.vel.limit(speed);
                    this.vel = this.vel.mult(0.98); 
                } else {
                    this.vel = dir.normalize().mult(speed);
                }

                this.pos = this.pos.add(this.vel);

                // Boundary
                const distFromCenter = this.pos.dist(new Vector(0, 0));
                if (distFromCenter + this.radius > mapRadius) {
                    let angle = Math.atan2(this.pos.y, this.pos.x);
                    let borderX = Math.cos(angle) * (mapRadius - this.radius);
                    let borderY = Math.sin(angle) * (mapRadius - this.radius);
                    this.pos = new Vector(borderX, borderY);
                    if (frictionMode === 'slippery') this.vel = this.vel.mult(-0.5);
                }

                // Timers
                if (this.speedBoostTimer > 0) {
                    this.speedBoostTimer--;
                    if(this.speedBoostTimer <= 0) this.speedBoost = 1;
                }
                if (this.shieldTimer > 0) {
                    this.shieldTimer--;
                    if(this.shieldTimer <= 0) this.shield = false;
                }
            }

            checkCollisions(food, powerUps, otherBlobs) {
                // Eat Food
                for (let i = food.length - 1; i >= 0; i--) {
                    if (this.pos.dist(food[i].pos) < this.radius + food[i].radius) {
                        this.mass += food[i].mass;
                        this.updateRadius();
                        food.splice(i, 1);
                        // Respawn food using regular random to keep game dynamic
                        spawnFood(1, false); 
                    }
                }

                // Eat PowerUps
                for (let i = powerUps.length - 1; i >= 0; i--) {
                    if (this.pos.dist(powerUps[i].pos) < this.radius + powerUps[i].radius) {
                        this.applyPowerUp(powerUps[i].type);
                        powerUps.splice(i, 1);
                        setTimeout(() => spawnPowerUp(1, false), 5000);
                    }
                }

                // Eat/Get Eaten
                for (let other of otherBlobs) {
                    if (other === this) continue;
                    
                    let dist = this.pos.dist(other.pos);
                    
                    if (dist < this.radius && this.mass > other.mass * 1.2 && !other.shield) {
                        this.mass += other.mass;
                        this.updateRadius();
                        other.markedForDeletion = true;
                        
                        if (!this.isBot) {
                            showNotification("You ate " + other.name + "!", "text-green-400");
                        }
                    }
                }
            }

            applyPowerUp(type) {
                if (this.isBot) return;
                
                let msg = "";
                let color = "";

                if (type === 'speed') {
                    this.speedBoost = 2;
                    this.speedBoostTimer = 300; 
                    msg = "SPEED BOOST!";
                    color = "text-yellow-400";
                } else if (type === 'shield') {
                    this.shield = true;
                    this.shieldTimer = 300;
                    msg = "SHIELD ACTIVATED!";
                    color = "text-blue-400";
                } else if (type === 'mass') {
                    this.mass += 50;
                    this.updateRadius();
                    msg = "MASS SPIKE!";
                    color = "text-green-400";
                }
                
                showNotification(msg, color);
            }

            draw(ctx) {
                ctx.beginPath();
                ctx.arc(this.pos.x, this.pos.y, this.radius, 0, Math.PI * 2);
                
                if (this.shield) {
                    ctx.strokeStyle = '#60a5fa';
                    ctx.lineWidth = 5;
                    ctx.stroke();
                }
                if (this.speedBoost > 1) {
                    ctx.shadowBlur = 20;
                    ctx.shadowColor = this.color;
                } else {
                    ctx.shadowBlur = 0;
                }

                ctx.fillStyle = this.color;
                ctx.fill();
                
                ctx.shadowBlur = 0;

                if (!this.shield) {
                    ctx.strokeStyle = adjustColor(this.color, -40);
                    ctx.lineWidth = this.radius * 0.05;
                    ctx.stroke();
                }

                ctx.fillStyle = '#FFF';
                ctx.font = `900 ${Math.max(10, this.radius * 0.4)}px 'Nunito'`;
                ctx.textAlign = 'center';
                ctx.textBaseline = 'middle';
                ctx.fillText(this.name, this.pos.x, this.pos.y);
            }
        }

        class Food extends Entity {
            constructor(x, y, color) {
                super(x, y, Math.random() * 2 + 1, color);
            }
            draw(ctx) {
                ctx.beginPath();
                ctx.arc(this.pos.x, this.pos.y, this.radius, 0, Math.PI * 2);
                ctx.fillStyle = this.color;
                ctx.fill();
            }
        }

        class PowerUp extends Entity {
            constructor(x, y, type) {
                super(x, y, 20, '#FFF');
                this.type = type; 
                this.rot = 0;
            }

            draw(ctx) {
                this.rot += 0.05;
                ctx.save();
                ctx.translate(this.pos.x, this.pos.y);
                ctx.rotate(this.rot);

                ctx.beginPath();
                if (this.type === 'speed') {
                    ctx.fillStyle = '#facc15';
                    drawPolygon(ctx, 0, 0, 3, 15);
                } else if (this.type === 'shield') {
                    ctx.fillStyle = '#60a5fa';
                    drawPolygon(ctx, 0, 0, 6, 15);
                } else if (this.type === 'mass') {
                    ctx.fillStyle = '#4ade80';
                    ctx.fillRect(-12, -4, 24, 8);
                    ctx.fillRect(-4, -12, 8, 24);
                }
                
                ctx.fill();
                ctx.shadowBlur = 15;
                ctx.shadowColor = ctx.fillStyle;
                ctx.strokeStyle = '#fff';
                ctx.lineWidth = 2;
                ctx.stroke();
                ctx.restore();
            }
        }

        // --- Utility Functions ---

        function getRandomColor(isBright = true) {
            const h = Math.floor(Math.random() * 360);
            const s = isBright ? 80 + Math.random() * 20 : 60;
            const l = isBright ? 50 + Math.random() * 10 : 40;
            return `hsl(${h}, ${s}%, ${l}%)`;
        }

        function adjustColor(color, amount) {
            return color; 
        }

        function randomPositionInCircle(radius, useSeed=false) {
            const rVal = useSeed ? seededRandom() : Math.random();
            const angleVal = useSeed ? seededRandom() : Math.random();
            
            const angle = angleVal * Math.PI * 2;
            const r = Math.sqrt(rVal) * radius; 
            return new Vector(r * Math.cos(angle), r * Math.sin(angle));
        }

        function drawPolygon(ctx, x, y, sides, radius) {
            if (sides < 3) return;
            const a = (Math.PI * 2) / sides;
            ctx.moveTo(x + radius * Math.cos(0), y + radius * Math.sin(0));
            for (let i = 1; i < sides; i++) {
                ctx.lineTo(x + radius * Math.cos(a * i), y + radius * Math.sin(a * i));
            }
            ctx.closePath();
        }

        // --- Game Logic ---

        function initGame() {
            canvas = document.getElementById('gameCanvas');
            ctx = canvas.getContext('2d');
            resize();
            window.addEventListener('resize', resize);
            
            // Key Listeners
            window.addEventListener('keydown', (e) => {
                if (keys.hasOwnProperty(e.key)) keys[e.key] = true;
            });
            
            window.addEventListener('keyup', (e) => {
                if (keys.hasOwnProperty(e.key)) keys[e.key] = false;
            });

            // Setup Menu
            const usernameInput = document.getElementById('username-input');
            const serverInput = document.getElementById('server-code');
            const playBtn = document.getElementById('play-btn');

            playBtn.addEventListener('click', () => {
                const name = usernameInput.value || "Anoymous";
                const serverCode = serverInput.value;
                
                // Generate numeric seed from string code
                if(serverCode) {
                    let val = 0;
                    for(let i=0; i<serverCode.length; i++) val += serverCode.charCodeAt(i);
                    seed = val * 100;
                } else {
                    seed = Math.random() * 10000;
                }

                startGame(name);
            });
        }

        function resize() {
            width = window.innerWidth;
            height = window.innerHeight;
            canvas.width = width;
            canvas.height = height;
        }

        function selectMode(btn, mode) {
            document.querySelectorAll('.mode-btn').forEach(b => {
                b.classList.remove('bg-indigo-100', 'text-indigo-700', 'ring-2', 'ring-indigo-500');
                b.classList.add('bg-gray-100', 'text-gray-600');
            });
            btn.classList.remove('bg-gray-100', 'text-gray-600');
            btn.classList.add('bg-indigo-100', 'text-indigo-700', 'ring-2', 'ring-indigo-500');
            gameMode = mode;
        }

        function spawnFood(count, useSeed=false) {
            for (let i = 0; i < count; i++) {
                const pos = randomPositionInCircle(CONFIG.mapRadius, useSeed);
                entities.food.push(new Food(pos.x, pos.y, getRandomColor()));
            }
        }

        function spawnBots(count, useSeed=false) {
            for (let i = 0; i < count; i++) {
                const pos = randomPositionInCircle(CONFIG.mapRadius, useSeed);
                // Pick name deterministically if seeded
                const nameIdx = useSeed ? Math.floor(seededRandom() * CONFIG.names.length) : Math.floor(Math.random() * CONFIG.names.length);
                const name = CONFIG.names[nameIdx];
                
                const mass = CONFIG.initialMass + (useSeed ? seededRandom() : Math.random()) * 50;
                entities.bots.push(new Blob(pos.x, pos.y, mass, getRandomColor(), name, true));
            }
        }

        function spawnPowerUp(count, useSeed=false) {
            const types = ['speed', 'shield', 'mass'];
            for(let i = 0; i< count; i++) {
                const pos = randomPositionInCircle(CONFIG.mapRadius, useSeed);
                const typeIdx = useSeed ? Math.floor(seededRandom() * types.length) : Math.floor(Math.random() * types.length);
                const type = types[typeIdx];
                entities.powerUps.push(new PowerUp(pos.x, pos.y, type));
            }
        }

        function startGame(username) {
            document.getElementById('start-screen').classList.add('hidden');
            document.getElementById('leaderboard').classList.remove('hidden');
            document.getElementById('game-over-screen').classList.add('hidden');
            
            isPlaying = true;
            
            entities.player = new Blob(0, 0, CONFIG.initialMass, '#3b82f6', username, false);
            entities.bots = [];
            entities.food = [];
            entities.powerUps = [];

            // Initial spawn uses seed for "Server" feel
            spawnFood(CONFIG.foodCount, true);
            spawnBots(CONFIG.botCount, true);
            spawnPowerUp(CONFIG.powerUpCount, true);

            lastTime = performance.now();
            requestAnimationFrame(gameLoop);
        }

        function gameLoop(timestamp) {
            if (!isPlaying) return;
            lastTime = timestamp;
            update();
            render();
            requestAnimationFrame(gameLoop);
        }

        function update() {
            const player = entities.player;

            // 1. Update Player Input (Arrow Keys)
            let inputVector = new Vector(0, 0);
            if (keys.ArrowUp || keys.w || keys.W) inputVector.y -= 1;
            if (keys.ArrowDown || keys.s || keys.S) inputVector.y += 1;
            if (keys.ArrowLeft || keys.a || keys.A) inputVector.x -= 1;
            if (keys.ArrowRight || keys.d || keys.D) inputVector.x += 1;

            if (inputVector.mag() > 0) {
                // Project a target far away in that direction
                const target = player.pos.add(inputVector.normalize().mult(500));
                player.move(target.sub(player.pos), CONFIG.mapRadius, gameMode);
            } else {
                // Decelerate/Stop if no keys pressed (or keep drifting if frictionless)
                if (gameMode === 'slippery') {
                    player.move(new Vector(0,0), CONFIG.mapRadius, gameMode);
                } else {
                    player.vel = player.vel.mult(0.8); // fast stop in normal mode
                    player.pos = player.pos.add(player.vel);
                }
            }
            
            player.checkCollisions(entities.food, entities.powerUps, entities.bots);

            // 2. Update Bots (Simple AI)
            entities.bots.forEach(bot => {
                let nearestFood = null;
                let nearestDist = Infinity;
                let predator = null;

                // Scan for food
                for (let f of entities.food) {
                    if (Math.random() > 0.1) continue; 
                    const d = bot.pos.dist(f.pos);
                    if (d < nearestDist) {
                        nearestDist = d;
                        nearestFood = f;
                    }
                }

                // Scan for threats
                if(entities.player.mass > bot.mass * 1.2 && entities.player.pos.dist(bot.pos) < 300) {
                    predator = entities.player;
                }

                let targetDir = new Vector(0,0);
                
                if (predator) {
                    targetDir = bot.pos.sub(predator.pos); // Vector away from predator
                } else if (nearestFood) {
                    targetDir = nearestFood.pos.sub(bot.pos); // Vector towards food
                } else {
                    // Random wander
                    targetDir = new Vector((Math.random() - 0.5), (Math.random() - 0.5));
                }

                bot.move(targetDir, CONFIG.mapRadius, gameMode);
                bot.checkCollisions(entities.food, entities.powerUps, [entities.player, ...entities.bots]);
            });

            // 3. Cleanup Dead Entities
            if (entities.player.markedForDeletion) {
                gameOver();
            }

            const aliveBots = [];
            entities.bots.forEach(bot => {
                if (!bot.markedForDeletion) {
                    aliveBots.push(bot);
                } else {
                    const dropCount = Math.min(20, Math.floor(bot.mass / 10));
                    for(let k=0; k<dropCount; k++) {
                        const offset = new Vector((Math.random()-0.5)*bot.radius, (Math.random()-0.5)*bot.radius);
                        entities.food.push(new Food(bot.pos.x + offset.x, bot.pos.y + offset.y, bot.color));
                    }
                }
            });
            entities.bots = aliveBots;

            if (entities.bots.length < CONFIG.botCount) {
                spawnBots(1, false); // New bots are random, not seeded
            }

            // 4. Update Leaderboard
            updateLeaderboard();
        }

        function render() {
            ctx.fillStyle = gameMode === 'dark' ? '#000' : '#1a1a2e';
            ctx.fillRect(0, 0, width, height);

            const player = entities.player;
            let targetZoom = 40 / player.radius; 
            targetZoom = Math.max(0.1, Math.min(1.5, targetZoom));
            
            camera.zoom += (targetZoom - camera.zoom) * CONFIG.zoomSpeed;
            camera.x = player.pos.x;
            camera.y = player.pos.y;

            ctx.save();
            ctx.translate(width / 2, height / 2);
            ctx.scale(camera.zoom, camera.zoom);
            ctx.translate(-camera.x, -camera.y);

            ctx.beginPath();
            ctx.arc(0, 0, CONFIG.mapRadius, 0, Math.PI * 2);
            ctx.fillStyle = gameMode === 'dark' ? '#111' : '#222436';
            ctx.fill();
            ctx.strokeStyle = gameMode === 'dark' ? '#f0f' : '#444c6e';
            ctx.lineWidth = 50;
            ctx.stroke();
            
            drawGrid(ctx, CONFIG.mapRadius);

            entities.food.forEach(f => f.draw(ctx));
            entities.powerUps.forEach(p => p.draw(ctx));
            entities.bots.forEach(b => b.draw(ctx));

            if (!player.markedForDeletion) {
                player.draw(ctx);
            }

            ctx.restore();
        }

        function drawGrid(ctx, size) {
            ctx.strokeStyle = gameMode === 'dark' ? 'rgba(0, 255, 0, 0.1)' : 'rgba(255, 255, 255, 0.05)';
            ctx.lineWidth = 2;
            const step = 200;
            
            for (let x = -size; x <= size; x += step) {
                ctx.beginPath();
                ctx.moveTo(x, -size);
                ctx.lineTo(x, size);
                ctx.stroke();
            }
            for (let y = -size; y <= size; y += step) {
                ctx.beginPath();
                ctx.moveTo(-size, y);
                ctx.lineTo(size, y);
                ctx.stroke();
            }
        }

        function updateLeaderboard() {
            if (performance.now() % 500 > 20) return;

            const allEntities = [entities.player, ...entities.bots];
            allEntities.sort((a, b) => b.mass - a.mass);

            const list = document.getElementById('leaderboard-list');
            list.innerHTML = '';

            const top5 = allEntities.slice(0, 5);
            top5.forEach(e => {
                const li = document.createElement('li');
                li.className = e === entities.player ? 'text-yellow-400 font-black' : 'text-gray-300';
                li.innerText = `${e.name} (${Math.floor(e.mass)})`;
                list.appendChild(li);
            });

            document.getElementById('score-display').innerText = Math.floor(entities.player.mass);
            const rank = allEntities.indexOf(entities.player) + 1;
            document.getElementById('rank-display').innerText = rank;
        }

        function showNotification(text, colorClass) {
            const container = document.getElementById('notification-area');
            const el = document.createElement('div');
            el.className = `text-4xl font-black ${colorClass} powerup-text drop-shadow-md text-center whitespace-nowrap`;
            el.innerText = text;
            container.appendChild(el);
            setTimeout(() => el.remove(), 2000);
        }

        function gameOver() {
            isPlaying = false;
            document.getElementById('game-over-screen').classList.remove('hidden');
            document.getElementById('final-score').innerText = Math.floor(entities.player.mass);
        }

        function resetGame() {
            document.getElementById('game-over-screen').classList.add('hidden');
            document.getElementById('start-screen').classList.remove('hidden');
        }

        window.onload = initGame;

    </script>
</body>
</html>
