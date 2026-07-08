
--点击玩家弹出
local superClass = Drequire("game.PVE2023.PVEMapTileBaseBtns")
local PVEMapPlayerTileBtns = class('PVEMapPlayerTileBtns', superClass)
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local SHOW_TYPE = {
    SELF_REVIVE = 1,
    OTHERS_REVIVE = 2,
    DEDUCT_INFO = 3
}

function PVEMapPlayerTileBtns:create( index )
    local tile = PVEMapPlayerTileBtns.new(index)
    if tile:initView(index) then
        return tile
    end
end
function PVEMapPlayerTileBtns:initView( index )
    registerNodeEventHandler(self)
    self.index = index
    return true
end

function PVEMapPlayerTileBtns:addFunBtn()
    local instance =  PVEMapController:call("getInstance")
	local cityInfo = instance:call("getCityInfoByIndex", self.index)
    
    if not cityInfo then
        return false
    end
    self.ctrl =  require("game.PVE2023.PVEMapCtl").getInstance()
    local pveConfig =self.ctrl:getPVEConfig()
    self.userStatusConfig = pveConfig:getSettingConfig("user_status")
    self.dyingTime = tonumber(self.userStatusConfig.k1  or 3600)
    local luaMap = cityInfo:call("getLuaMap")
    local uid =  luaMap.ownerId
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo:getProperty("puid")
    self.isSelf =  myUid ==  uid
    self.uid = uid
    --濒死显示
    self.curToops = atoi(luaMap.curToops)
    if self.curToops <= 0 then
        local str = self.isSelf and "52630477" or "52630474"
        local iconStr = self.isSelf and "PVE_icon_fuhuo.png" or "PVE_icon_jiuyuan.png"
        self:addBtn({
            icon = iconStr,
            text = str,
            callback = function ()
                self:revive()
                self:onHide()
            end
        })
    end

    if not self.isSelf  then
        self:addBtn({
            icon = "PVE_icon_chakan.png",
            text = "105384",
            callback = function ()
                self:info()
                self:onHide()
            end
        })
    end
end

function PVEMapPlayerTileBtns:info()
    if self.isSelf then
        return
    end
   
    local view = Drequire("game.PVE2023.PVERole.PVEOtherRoleView"):create({pointId =  self.index, uid = self.uid})
    PopupViewController:addPopupView(view)
end

function PVEMapPlayerTileBtns:revive()
    if self:isFight() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52630713"))
        return
    end

    if not self.isSelf and PVEDataCtl:getCurToops() <= 0 then
        local confirm = function() 
            local data = {
                type = SHOW_TYPE.SELF_REVIVE,
                pointId = self.index,
                reviveTime = self.dyingTime,
            }
            local view = Drequire("game.PVE2023.PVERole.PVERoleReviveView"):create(data)
            PopupViewController:addPopupView(view)
        end
    
        YesNoDialog:show(getLang("52630789"), confirm)
    else

        local data = {
            type = self.isSelf and SHOW_TYPE.SELF_REVIVE or SHOW_TYPE.OTHERS_REVIVE,
            pointId = self.index,
            reviveTime = self.dyingTime,
        }
        local view = Drequire("game.PVE2023.PVERole.PVERoleReviveView"):create(data)
        PopupViewController:addPopupView(view)
    end
end

function PVEMapPlayerTileBtns:isFight()
    local instance = PVEMapController:call("getInstance")
    local mType = instance:call("getMyMarchMType") --行军类型
    return mType == PVEMapConst.MarchType.PVE_WORLD_FIGHT 
    or mType == PVEMapConst.MarchType.PVE_WORLD_EXPLORE
    or mType == PVEMapConst.MarchType.PVE_TEAM_BATTLE
    or mType == PVEMapConst.MarchType.PVE_TEAM_BATTLE_JOIN
end

function PVEMapPlayerTileBtns:onEnter()
end

function PVEMapPlayerTileBtns:onExit()

end

return PVEMapPlayerTileBtns

