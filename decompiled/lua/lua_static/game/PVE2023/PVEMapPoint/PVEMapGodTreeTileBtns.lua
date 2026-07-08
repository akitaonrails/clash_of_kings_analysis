
--点中心树弹出
local superClass = Drequire("game.PVE2023.PVEMapTileBaseBtns")
local PVEMapGodTreeTileBtns = class('PVEMapGodTreeTileBtns', superClass)
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
function PVEMapGodTreeTileBtns:create( index )
    local tile = PVEMapGodTreeTileBtns.new(index)
    if tile:initView(index) then
        return tile
    end
end
function PVEMapGodTreeTileBtns:initView( index )
   
    self.index = index

    return true
end

function PVEMapGodTreeTileBtns:addFunBtn()
    local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
	local instance =  PVEMapController:call("getInstance")

    local cityInfo = instance:call("getCityInfoByIndex",  self.index)
    local luaMap = cityInfo:call("getLuaMap")
    local buildState = luaMap.buildState
    if buildState == PVEMapConst.BUILD_STATE.MONSTER then
        self:addBtn({
            icon = "PVE_icon_zhandou.png",
            text = "52630570", --攻打
            callback = function ()
                self:attack()
                self:onHide()
            end
        })
        
    end
    self:addBtn({
        icon = "PVE_icon_paihangbang.png",
        text = "683940",
        callback = function ()
            self:rank()
            self:onHide()
        end
    })

end
--排行榜
function PVEMapGodTreeTileBtns:rank()
    local params = {
        showType = 1, -- 总览
        index = self.index
    }
   local view =  Drequire("game.PVE2023.PVEMapPoint.PVEMonsterRankView"):create(params)
   if view then
       PopupViewController:addPopupView(view)
   end
end

--攻打
function PVEMapGodTreeTileBtns:attack()
    local view = Drequire("game.PVE2023.PVEMapPoint.PVEMonsterPopView"):create( {index=self.index})
    if view then
        PopupViewController:addPopupView(view)
    end
   
end


function PVEMapGodTreeTileBtns:onEnter()
 
end

function PVEMapGodTreeTileBtns:onExit()
   
end

return PVEMapGodTreeTileBtns

