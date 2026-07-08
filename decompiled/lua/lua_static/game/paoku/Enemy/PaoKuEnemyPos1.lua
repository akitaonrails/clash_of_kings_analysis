local PaoKuEnemyPos1 = class("PaoKuEnemyPos1")

function PaoKuEnemyPos1:create(ctrl)
    local ret = PaoKuEnemyPos1.new()
    ret:initView(ctrl)
    return ret
end

function PaoKuEnemyPos1:initView(ctrl)
end

--- spawnScale: spawn 行 y 处实际的 enemy scale；未传则退回 enemyParam.startScale。
---   出生点不一定在 enemyBirthPos.y（PaoKuLevelCtrl:getStartPos 的 posY 可 < 1，
---   spawn y 落到 (bottom_y, birthY) 之间），此时实际 scale > startScale，
---   按 startScale 算间隔会偏小、出生时 enemy 视觉重叠。
function PaoKuEnemyPos1:getPosArray(enemyParam, param, totalWidth, spawnScale)
    local width = enemyParam.collisionSize.width * (spawnScale or enemyParam.startScale)
    local array = {}
    local col = math.floor(totalWidth / width)
    local row = math.floor(param.enemyNumber / col) + 1
    for i=1,row do
        local startPos = cc.p(0, 0)
        if col % 2 == 0 then
            startPos.x = startPos.x + width /2
        end
        local side = 1
        for j=1, col do
            startPos.x = startPos.x + side * width * (j-1)
            local pos = cc.p(startPos.x, startPos.y)
            pos.y = pos.y + (i - 1) * enemyParam.collisionSize.height
            table.insert(array, pos)
            side = side * -1
        end
    end
    return array
end

return PaoKuEnemyPos1