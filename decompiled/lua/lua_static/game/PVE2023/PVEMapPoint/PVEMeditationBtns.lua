
--弹出圈
local superClass = Drequire("game.PVE2023.PVEMapTileBaseBtns")
local PVEMeditationBtns = class('PVEMeditationBtns', superClass)
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local PVEMapCtl = require("game.PVE2023.PVEMapCtl").getInstance()
function PVEMeditationBtns:create( index )
    local tile = PVEMeditationBtns.new(index)
    if tile:initView(index) then
        return tile
    end
end
function PVEMeditationBtns:initView( index )
   
    self.index = index

    return true
end

function PVEMeditationBtns:addFunBtn()
    local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
	local instance =  PVEMapController:call("getInstance")

    local cityInfo = instance:call("getCityInfoByIndex",  self.index)
    local luaMap = cityInfo:call("getLuaMap")
    local buildState = luaMap.buildState
    self.buildState = buildState
    if buildState == PVEMapConst.BUILD_STATE.DONATE then
        self:addBtn({
            icon = "PVE_icon_xiujian.png",
            text = "52045267",
            callback = function ()
                self:donate()
                self:onHide()
            end
        })
        return
    end
    if buildState == PVEMapConst.BUILD_STATE.IDLE then
        local cityType = cityInfo:getProperty("cityType")
        if PVEMapCtl:pointTypeIsMeditation(cityType) then
         
            self:addBtn({
                icon = "PVE_icon_zhiliao.png",
                text = "102147",
                callback = function ()
                    self:cure()
                    self:onHide()
                end
            })
       end
    end

end
--修建
function PVEMeditationBtns:donate()
    --弹出捐献面板
    local view = Drequire("game.PVE2023.PVEDonate"):create(self.index)
    if view then
        PopupViewController:addPopupView(view)
    end
   
end
--治疗
function PVEMeditationBtns:cure()
    --弹出治疗面板
    PVEMapCtl:reqPointDetail( self.index)
   
end

function PVEMeditationBtns:refreshHeal(tbl)
    --建筑状态是捐献
    if  self.buildState == PVEMapConst.BUILD_STATE.DONATE then
        return 
    end

    local healInfo = tbl.buildInfo.healInfo
    local heals = healInfo.heals or {}
    if not table.isNilOrEmpty(heals) then
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local myUid = playerInfo:getProperty("puid") 
        local isSelfHealing = false
        local selfHealTimeData
        for i,v in ipairs(heals) do
           if v.uid == myUid then
              isSelfHealing = true
              selfHealTimeData = {startT = tonumber(v.healTime/1000) ,endT = tonumber(v.healEndTime/1000),healToops = tonumber(v.healToops or 0)}
              break
           end
        end
       
        local config = PVEMapCtl:getPVEConfig():getCarrierConfig(tbl.buildInfo.buildId)
        local maxUser = tonumber(config.max_user)
        if isSelfHealing or maxUser == #heals then
            --治疗队伍中有我 or  没有我满员
            --治疗中界面
            local view = Drequire("game.PVE2023.PVEHospitalHealing"):create(self.index,  tbl.buildInfo,selfHealTimeData)
            if view then
                PopupViewController:addPopupView(view)
            end
            return
        end
    end
    --治疗界面
    local view =  Drequire("game.PVE2023.PVEHospital"):create(self.index, tbl)
    if view then
        PopupViewController:addPopupView(view)
    end
end
function PVEMeditationBtns:onEnter()
 
    gNotifierCenter:listen("MSG_PVE_WORLD_GET_DETAIL", self.refreshHeal, self)
end

function PVEMeditationBtns:onExit()
    gNotifierCenter:ignore("MSG_PVE_WORLD_GET_DETAIL", self.refreshHeal, self)
end

return PVEMeditationBtns

