
local superClass = Drequire("game.PVE2023.PVEMapTileBaseBtns")
local PVEMapBlankTileBtns = class('PVEMapBlankTileBtns', superClass)
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local  PVEMapCtl =  require("game.PVE2023.PVEMapCtl").getInstance()
function PVEMapBlankTileBtns:create( index,tilePropertys )
    local tile = PVEMapBlankTileBtns.new(index)
    if tile:initView(index,tilePropertys) then
        return tile
    end
end
function PVEMapBlankTileBtns:initView( index ,tilePropertys)
    PVEMapCtl:reqPointDetail(index)
    self.tilePropertys = tilePropertys
    registerNodeEventHandler(self)
    self.m_lbDesc:setString(getLang("52630680"))
    if tilePropertys.type then
       local PVEConfig = PVEMapCtl:getPVEConfig()
        local config = PVEConfig:getCarrierConfigByType(tilePropertys.type,tilePropertys.level)
        self.m_lbDesc:setString(getLang(config.name).." Lv."..config.level_show)
        self.config = config
    end
   
    return true
end

function PVEMapBlankTileBtns:addFunBtn()
    self:addBtn({
        icon = "PVE_icon_tansuo.png",
        text = "52630366",
        callback = function ()
            self:explore()
            self:onHide()
        end
    })
end
function PVEMapBlankTileBtns:explore()
    --容错处理，当移动到某个地块还未到达时，点击终点地块会弹出功能圈，玩家到达后点击探索给出提示
    local instance = PVEMapController:call("getInstance")
    if self.index ==   instance:call("getSelfPointId") then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52630027"))
        return
    end
    if self:isFight() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52630713"))
        return
    end
    if PVEDataCtl:getCurToops() <= 0 then
        local ctrl =  require("game.PVE2023.PVEMapCtl").getInstance()
        local pveConfig = ctrl:getPVEConfig()
        local userStatusConfig = pveConfig:getSettingConfig("user_status")
        local dyingTime = tonumber(userStatusConfig.k1  or 3600)
        local data = {
            type = 1,
            pointId = PVEMapController:call("getInstance"):call("getSelfPointId"),
            reviveTime = dyingTime,
        }
        local view = Drequire("game.PVE2023.PVERole.PVERoleReviveView"):create(data)
        PopupViewController:addPopupView(view)
    else
        local function callBack()
            if not  self.config then
                --空地
               
                instance:call("reqMyMarchCommand", self.index, PVEMapConst.MarchType.PVE_WORLD_EXPLORE)
                return
            end
            -- 装饰物小树林等
            local view = Drequire("game.PVE2023.PVEMapPoint.PVEExploreView"):create( self.index,self.config)
            PopupViewController:addPopupView(view)
        end
        if  self.dstMarchSize and  self.dstMarchSize > 0 then
            PVEMapCtl:showMarchSecondConfim(self.dstMarchSize,callBack)
            return
        end
        callBack()
    end
end

function PVEMapBlankTileBtns:isFight()
    local instance = PVEMapController:call("getInstance")
    local mType = instance:call("getMyMarchMType") --行军类型
    return mType == PVEMapConst.MarchType.PVE_WORLD_FIGHT 
    or mType == PVEMapConst.MarchType.PVE_WORLD_EXPLORE
    or mType == PVEMapConst.MarchType.PVE_TEAM_BATTLE
    or mType == PVEMapConst.MarchType.PVE_TEAM_BATTLE_JOIN
end
function PVEMapBlankTileBtns:setDetailData(tbl)
    self.dstMarchSize = tonumber(tbl.dstMarchSize or 0)
end
function PVEMapBlankTileBtns:onEnter()
    gNotifierCenter:listen("MSG_PVE_WORLD_GET_DETAIL", self.setDetailData, self)
end

function PVEMapBlankTileBtns:onExit()
    gNotifierCenter:ignore("MSG_PVE_WORLD_GET_DETAIL", self.setDetailData, self)
end


return PVEMapBlankTileBtns

