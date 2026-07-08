
--点击boss弹出
local superClass = Drequire("game.PVE2023.PVEMapTileBaseBtns")
local PVEMapBossTileBtns = class('PVEMapBossTileBtns', superClass)
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
function PVEMapBossTileBtns:create( index )
    local tile = PVEMapBossTileBtns.new(index)
    if tile:initView(index) then
        return tile
    end
end
function PVEMapBossTileBtns:initView( index )
   
    self.index = index

    return true
end

function PVEMapBossTileBtns:addFunBtn()
    self:addBtn({
        icon = "PVE_icon_zhandou.png",
        text = "682082",
        callback = function ()
            self:attack()
            self:onHide()
        end
    })

    self:addBtn({
        icon = "PVE_icon_paihangbang.png",
        text = "620053",
        callback = function ()
            self:rank()
            self:onHide()
        end
    })
end

--攻击
function PVEMapBossTileBtns:attack()
    local view = Drequire("game.PVE2023.PVEMapPoint.PVEMonsterPopView"):create({index=self.index})
    if view then
        PopupViewController:addPopupView(view)
    end
end

--排行榜
function PVEMapBossTileBtns:rank()
    local params = {
        showType = 1, -- 总览
        index = self.index
    }
   local view =  Drequire("game.PVE2023.PVEMapPoint.PVEMonsterRankView"):create(params)
   if view then
       PopupViewController:addPopupView(view)
   end
   
end

function PVEMapBossTileBtns:onEnter()
 
  
end

function PVEMapBossTileBtns:onExit()
   
end
return PVEMapBossTileBtns

