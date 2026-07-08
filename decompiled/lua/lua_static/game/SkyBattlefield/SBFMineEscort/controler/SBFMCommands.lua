local SBFMCommands = class("SBFMCommands")

----登录----
local LoginSynCmd = class("LoginSynCmd", LuaCommandBase)
function LoginSynCmd:send2Server()
    local cmd = LoginSynCmd.new()
    cmd:initWithName("skyBigEscort.login")
    cmd:send()
end

function LoginSynCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    SBFMController.getInstance():initQueue(tbl)
    return true
end

local TestEscortCmd =  class("RecieveCmd", LuaCommandBase)
function TestEscortCmd:send2Server(data)
    local cmd = TestEscortCmd.new()
    cmd:initWithName("skyBigEscort.testEscort")
    cmd:putParam("index", CCInteger:create(data.index))
    cmd:putParam("type", CCInteger:create(data.type))
    cmd:send()
end 

function TestEscortCmd:handleReceive(dict)
end 
----押镖----
local RecieveCmd = class("RecieveCmd", LuaCommandBase)
function RecieveCmd:send2Server(data)
    local cmd = RecieveCmd.new()
    cmd:initWithName("skyBigEscort.receive")
    cmd:putParam("type", CCInteger:create(data.type))
    cmd:putParam("generalId", CCString:create(data.generalId))
    cmd:putParam("petDragonUid", CCString:create(data.petDragonUid))
    cmd:putParam("aormationId", CCString:create(data.aormationId))
    if not string.isNilOrEmpty(data.battleBookUuid) then
        cmd:putParam("battleBookUuid", CCString:create(data.battleBookUuid))
    end
    if isFunOpenByKey('formation_train') then
        local formationTrain = tonumber(data.aormationId)
        if formationTrain then
            cmd:putParam("formationTrain",CCInteger:create(formationTrain))
        end
    end 
    cmd.soldiers = data.soldiers
    cmd:putParam("soldiers", luaToDict4Cmd(data.soldiers))
    cmd:putParam("unStop", CCBool:create(data.unStop))
    if data.isPayInsurance then
        cmd:putParam("isPayInsurance", CCBool:create(data.isPayInsurance))
    end
	cmd:send()
end

function RecieveCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "skyBigEscort.receive" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
    end
    
    local tbl = dictToLuaTable(params)
    if tbl.errorCode and tbl.errorCode ~= "" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(tbl.errorCode))
        SBFEController.getInstance():revertSoilders(self.soldiers)
        return true
    end

    if tbl.gold then
        GlobalData:call("getPlayerInfo"):setProperty("gold", atoi(tbl.gold))
		CCSafeNotificationCenter:call("postNotification", "city_resources_update")
    end

    local selfPoint = WorldController:call("getInstance"):getProperty("selfPoint")
    local index = WorldController:call("getIndexByPoint", selfPoint)
	if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
		WorldMapView:call("instance"):call("gotoTilePoint", selfPoint)
	else
		SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, index)
	end

    --跟踪接镖队伍
    if tbl.uuid then
        SBFEController.getInstance().followMarchId = tbl.uuid
        SBFEController.getInstance().willShowMarchId = tbl.uuid
    end

    --重置每个驿站刷新提示
    for index = 1, 4 do
        local setKey = "CommercialTip" .. index
        cc.UserDefault:getInstance():setBoolForKey(setKey, true)
    end
    cc.UserDefault:getInstance():flush()

    return true
end 

----攻击/攻击集结----
local AttackCmd = class("AttackCmd", LuaCommandBase)
function AttackCmd:send2Server(data)
    local cmd = AttackCmd.new()
    cmd:initWithName("skyBigEscort.attack")
    cmd:putParam("uuid", CCString:create(data.uuid))
    cmd:putParam("generalId", CCString:create(data.generalId))
    cmd:putParam("petDragonUid", CCString:create(data.petDragonUid))
    cmd:putParam("aormationId", CCString:create(data.aormationId))
    if not string.isNilOrEmpty(data.battleBookUuid) then
        cmd:putParam("battleBookUuid", CCString:create(data.battleBookUuid))
    end
    if isFunOpenByKey('formation_train') then
        local formationTrain = tonumber(data.aormationId)
        if formationTrain then
            cmd:putParam("formationTrain",CCInteger:create(formationTrain))
        end
    end 

    if data.isTeam then 
        cmd:putParam("isTeam", CCInteger:create(tonumber(data.isTeam)))

        if data.teamId then 
            cmd:putParam("teamId", CCString:create(data.teamId))
        end 
        
        if data.wtIndex and  data.wtIndex ~= "" then 
            cmd:putParam("wtIndex", CCInteger:create(tonumber(data.wtIndex)))
        end 
        if data.isSuper then
            cmd:putParam("isSuper", CCInteger:create(tonumber(data.isSuper)))
        end
    end 

   

    cmd.soldiers = data.soldiers
    cmd:putParam("soldiers", luaToDict4Cmd(data.soldiers))
	cmd:send()
end

function AttackCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "skyBigEscort.attack" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
    end
    
    local tbl = dictToLuaTable(params)
    if tbl.errorCode and tbl.errorCode ~= "" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(tbl.errorCode))
        SBFEController.getInstance():revertSoilders(self.soldiers)
        return true
    end
    PopupViewController:call("removeAllPopupView")
   
    
    local playerInfo = GlobalData:call("getPlayerInfo")
    playerInfo:setProperty("protectTimeStamp", 0)

    if tbl.infoDic.isTeam == 1 then 
         local  data = {}
        data.teamId = tbl.teamId
        data.isMoveTag = true
        local warCtl =  require("game.SkyBattlefield.SBFView.SBFIView.controler.SkyCampWarController").getInstance()
        warCtl:openSkyCampWarDetailView(data)
    end 
   
 --   gNotifierCenter:trigger("update_skyCampWar_cancel",tbl) --关系项强UI
    return true
end 

----护卫/援助----
local AssistCmd = class("AssistCmd", LuaCommandBase)
function AssistCmd:send2Server(data)
    local cmd = AssistCmd.new()
    cmd:initWithName("skyBigEscort.assist")
    cmd:putParam("uuid", CCString:create(data.uuid))
    cmd:putParam("generalId", CCString:create(data.generalId))
    cmd:putParam("petDragonUid", CCString:create(data.petDragonUid))
    cmd:putParam("aormationId", CCString:create(data.aormationId))
    if not string.isNilOrEmpty(data.battleBookUuid) then
        cmd:putParam("battleBookUuid", CCString:create(data.battleBookUuid))
    end
    if isFunOpenByKey('formation_train') then
        local formationTrain = tonumber(data.aormationId)
        if formationTrain then
            cmd:putParam("formationTrain",CCInteger:create(formationTrain))
        end
    end 

    if data.isTeam then 
        cmd:putParam("isTeam", CCInteger:create(tonumber(data.isTeam)))

        if data.teamId then 
            cmd:putParam("teamId", CCString:create(data.teamId))
        end 
        
        if data.wtIndex and  data.wtIndex ~= "" then 
            cmd:putParam("wtIndex", CCInteger:create(tonumber(data.wtIndex)))
        end 
        
    end 
    
   

    cmd.soldiers = data.soldiers
    cmd:putParam("soldiers", luaToDict4Cmd(data.soldiers))
	cmd:send()
end

function AssistCmd:handleReceive(dict)
    local cmdname = dict:valueForKey("cmd"):getCString()
	if cmdname ~= "skyBigEscort.assist" then
		return false
	end
	
	local params = dict:objectForKey("params")
	if nil == params then
		return true
    end
    
    local tbl = dictToLuaTable(params)
    if tbl.errorCode and tbl.errorCode ~= "" then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(tbl.errorCode))
        SBFEController.getInstance():revertSoilders(self.soldiers)
        return true
    end
    PopupViewController:call("removeAllPopupView");

    local playerInfo = GlobalData:call("getPlayerInfo")
    playerInfo:setProperty("protectTimeStamp", 0)
    
  --  gNotifierCenter:trigger("update_skyCampWar_cancel",tbl) --关系项强UI
    return true
end 

----加速----
local AccelerateCmd = class("AccelerateCmd", LuaCommandBase)
function AccelerateCmd:send2Server(uuid, itemId)
    local cmd = AccelerateCmd.new()
    cmd:initWithName("skyBigEscort.accelerate")
    cmd:putParam("uuid", CCString:create(uuid))
    cmd:putParam("itemId", CCString:create(itemId))
	cmd:send()
end

function AccelerateCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    --dump(tbl, "AccelerateCmd handleReceive")
    return true
end 

----召回----
local RecallCmd = class("RecallCmd", LuaCommandBase)
function RecallCmd:send2Server(uuid)
    local cmd = RecallCmd.new()
    cmd:initWithName("skyBigEscort.recall")
    cmd:putParam("uuid", CCString:create(uuid))
    -- cmd:putParam("itemId", CCString:create(itemId))
	cmd:send()
end

function RecallCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end

    --dump(tbl, "RecallCmd handleReceive")
    return true
end 

----部队----
local ViewTroopCmd = class("ViewTroopCmd", LuaCommandBase)
function ViewTroopCmd:send2Server(uuid)
    local cmd = ViewTroopCmd.new()
    cmd:initWithName("skyBigEscort.troop")
    cmd:putParam("uuid", CCString:create(uuid))
	cmd:send()
end

function ViewTroopCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "ViewTroopCmd handleReceive")
    --部队详情页面
    CCSafeNotificationCenter:postNotification("COMMERCIAL_TROOPVIEW", params)
    return true
end 


----马车部队----
local ViewCaravanTroopCmd = class("ViewCaravanTroopCmd", LuaCommandBase)
function ViewCaravanTroopCmd:send2Server(uuid)
    local cmd = ViewCaravanTroopCmd.new()
    cmd:initWithName("skyBigEscort.caravanTroop")
    cmd:putParam("uuid", CCString:create(uuid))
	cmd:send()
end

function ViewCaravanTroopCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "ViewTroopCmd handleReceive")
    --部队详情页面
    CCSafeNotificationCenter:postNotification("COMMERCIAL_CARAVAN_TROOPVIEW", params)
    return true
end 

--------
local CaravanTroopDetailCmd = class("CaravanTroopDetailCmd", LuaCommandBase)
function CaravanTroopDetailCmd:send2Server(uuid)
    local cmd = CaravanTroopDetailCmd.new()
    cmd:initWithName("skyBigEscort.detail")
    cmd:putParam("uuid", CCString:create(uuid))
	cmd:send()
end

function CaravanTroopDetailCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
  
    CCSafeNotificationCenter:postNotification("GET_WORLD_DETAIL_CMD_BACK", params)
    return true
end 

----伪装部队----
local RefreshMultCmd = class("RefreshMultCmd", LuaCommandBase)
function RefreshMultCmd:send2Server(uuid)
    local cmd = RefreshMultCmd.new()
    cmd:initWithName("skyBigEscort.mask")
    cmd:putParam("uuid", CCString:create(uuid))
	cmd:send()
end

function RefreshMultCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "RefreshMultCmd handleReceive")
    CCSafeNotificationCenter:postNotification("COMMERCIAL_REFRESH_MULT", params)
    return true
end 

--敌军速度降低信息
local ReqEnemySpeedCmd = class("ReqEnemySpeedCmd", LuaCommandBase)
function ReqEnemySpeedCmd:send2Server(uuid)
    local cmd = ReqEnemySpeedCmd.new()
    cmd:initWithName("skyBigEscort.getDecrEnemySpeedRate")
    cmd:putParam("escortUuid", CCString:create(uuid))
	cmd:send()
end

function ReqEnemySpeedCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    -- dump(tbl, "ReqEnemySpeedCmd handleReceive")
    CCSafeNotificationCenter:postNotification("msg.skyBigEscort.speed", params)
    return true
end 

----援助----
local ReinforceCmd = class("ReinforceCmd", LuaCommandBase)
function ReinforceCmd:send2Server(uuid)
    local cmd = ReinforceCmd.new()
    cmd:initWithName("skyBigEscort.reinforce")
    cmd:putParam("uuid", CCString:create(uuid))
	cmd:send()
end

function ReinforceCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "ReinforceCmd handleReceive")
    CCSafeNotificationCenter:postNotification("SBFM_COMMERCIAL_ASSISTVIEW", params)
    return true
end 

----镖车----
local MineDataCmd = class("MineDataCmd", LuaCommandBase)
function MineDataCmd:send2Server()
    local cmd = MineDataCmd.new()
    cmd:initWithName("skyBigEscort.data")
	cmd:send()
end

function MineDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "MineDataCmd handleReceive")
    CCSafeNotificationCenter:postNotification("COMMERCIAL_MINE_PAGE", params)
    local data = dictToLuaTable(params)
    gNotifierCenter:trigger("SkyMineCartNodeIcon_view", data)
    return true
end 

----其他----
local OtherDataCmd = class("OtherDataCmd", LuaCommandBase)
function OtherDataCmd:send2Server()
    local cmd = OtherDataCmd.new()
    cmd:initWithName("skyBigEscort.other")
	cmd:send()
end

function OtherDataCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "OtherDataCmd handleReceive")
    CCSafeNotificationCenter:postNotification("SKY_COMMERCIAL_OTHER_PAGE", params)
    return true
end

----跳转----
local JumpCamelCmd = class("JumpCamelCmd", LuaCommandBase)
function JumpCamelCmd:send2Server(uuid)
    local cmd = JumpCamelCmd.new()
    cmd:initWithName("skyBigEscort.jump")
    cmd:putParam("uuid", CCString:create(uuid))
    cmd.uuid = uuid
	cmd:send()
end

function JumpCamelCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "JumpCamelCmd handleReceive")

    if tbl.tmpPointId then
        WorldController:call("getInstance"):setProperty("openTargetIndex", atoi(tbl.tmpPointId))
    else
        SBFEController.getInstance().followMarchId = self.uuid
        SBFEController.getInstance().willShowMarchId = self.uuid
    end

    if tbl.x and tbl.y then
        local point = ccp(atoi(tbl.x), atoi(tbl.y))
        if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
            local selfServerId = GlobalData:call("getPlayerInfo"):getProperty("selfServerId")
            WorldMapView:call("gotoTilePoint1", point, selfServerId)
        else
            local posIndex = WorldController:call("getIndexByPoint", point)
            SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, posIndex)
        end
    end

    CCSafeNotificationCenter:postNotification("COMMERCIAL_JUMP")
    return true
end  

----祝福----
local PrayCamelCmd = class("PrayCamelCmd", LuaCommandBase)
function PrayCamelCmd:send2Server(uuid)
    local cmd = PrayCamelCmd.new()
    cmd:initWithName("skyBigEscort.pray")
    cmd:putParam("uuid", CCString:create(uuid))
	cmd:send()
end

function PrayCamelCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    LuaController:flyHint("", "", getLang("41576127"))
    return true
end

----刷新----
local RefreshCamelCmd = class("RefreshCamelCmd", LuaCommandBase)
function RefreshCamelCmd:send2Server(configId)
    local cmd = RefreshCamelCmd.new()
    cmd:initWithName("skyBigEscort.refresh")
    cmd:putParam("configId", CCString:create(configId))
	cmd:send()
end

function RefreshCamelCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "RefreshCamelCmd handleReceive")
    
    if tbl.gold then
        GlobalData:call("getPlayerInfo"):setProperty("gold", atoi(tbl.gold))
		CCSafeNotificationCenter:call("postNotification", "city_resources_update")
    end
    
    CCSafeNotificationCenter:postNotification("COMMERCIAL_REFRESH", params)
    return true
end

----继续----
local ContinueCamelCmd = class("ContinueCamelCmd", LuaCommandBase)
function ContinueCamelCmd:send2Server(uuid)
    local cmd = ContinueCamelCmd.new()
    cmd:initWithName("skyBigEscort.continue")
    cmd:putParam("uuid", CCString:create(uuid))
    cmd.uuid = uuid
	cmd:send()
end

function ContinueCamelCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    PopupViewController:call("removeAllPopupView")
    return true
end

----时间----
local MarchTimeCmd = class("MarchTimeCmd", LuaCommandBase)
function MarchTimeCmd:send2Server(uuid)
    local cmd = MarchTimeCmd.new()
    cmd:initWithName("skyBigEscort.time")
    if uuid then
        cmd:putParam("uuid", CCString:create(uuid))
    end
	cmd:send()
end

function MarchTimeCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "MarchTimeCmd handleReceive")
    CCSafeNotificationCenter:postNotification("SKYMINEESCORT_MARCHTIME", params)
    return true
end

----侦查----
local ScoutCmd = class("ScoutCmd", LuaCommandBase)
function ScoutCmd:send2Server(index, uuid, name)
    local cmd = ScoutCmd.new()
    cmd:initWithName("skyBigEscort.scout")
    if index then
        cmd.index = index
        cmd:putParam("index", CCInteger:create(index))
    end
    if uuid then
        cmd.uuid = uuid
        cmd:putParam("uuid", CCString:create(uuid))
    end
    cmd.scoutName = name
	cmd:send()
end

function ScoutCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "ScoutCmd handleReceive")
    if self.index then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("41576227", self.scoutName))
    elseif self.uuid then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("41576228", self.scoutName))
    end
    return true
end

----保存----
local SaveRefreshCmd = class("SaveRefreshCmd", LuaCommandBase)
function SaveRefreshCmd:send2Server()
    local cmd = SaveRefreshCmd.new()
    cmd:initWithName("skyBigEscort.save")
	cmd:send()
end

function SaveRefreshCmd:handleReceive(dict)
    local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then return tbl end
    --dump(tbl, "SaveRefreshCmd handleReceive")
    CCSafeNotificationCenter:postNotification("COMMERCIAL_SAVEREFRESH", params)
    return true
end

------地图------
function SBFMCommands:syncQueue()
    LoginSynCmd:send2Server()
end

function SBFMCommands:receive(cmdData)
    RecieveCmd:send2Server(cmdData)
end


function SBFMCommands:test(cmdData)
    TestEscortCmd:send2Server(cmdData)
end

function SBFMCommands:attack(cmdData)
    AttackCmd:send2Server(cmdData)
end

function SBFMCommands:assist(cmdData)
    AssistCmd:send2Server(cmdData)
end

function SBFMCommands:accelerate(uuid, itemId)
    AccelerateCmd:send2Server(uuid, tostring(itemId))
end

function SBFMCommands:recall(uuid)
    RecallCmd:send2Server(uuid)
end

function SBFMCommands:reinforce(uuid)
    ReinforceCmd:send2Server(uuid)
end

function SBFMCommands:viewTroop(uuid)
    ViewTroopCmd:send2Server(uuid)
end


function SBFMCommands:ViewCaravanTroop(uuid)
    ViewCaravanTroopCmd:send2Server(uuid)
end

function SBFMCommands:CaravanDetailTroop(uuid)
    CaravanTroopDetailCmd:send2Server(uuid)
end

function SBFMCommands:refreshMult(uuid)
    RefreshMultCmd:send2Server(uuid)
end

function SBFMCommands:reqEnemySpeed(uuid)
    ReqEnemySpeedCmd:send2Server(uuid)
end

-------页面-------
function SBFMCommands:reqMineData()
    MineDataCmd:send2Server()
end

function SBFMCommands:reqOtherData()
    OtherDataCmd:send2Server()
end

function SBFMCommands:jumpCamel(uuid)
    JumpCamelCmd:send2Server(uuid)
end

function SBFMCommands:prayCamel(uuid)
    PrayCamelCmd:send2Server(uuid)
end

function SBFMCommands:refreshCamel(configId)
    RefreshCamelCmd:send2Server(configId)
end

function SBFMCommands:continueCamel(uuid)
    ContinueCamelCmd:send2Server(uuid)
end

function SBFMCommands:getMarchTime(uuid)
    MarchTimeCmd:send2Server(uuid)
end

function SBFMCommands:scout(index, uuid, name)
    ScoutCmd:send2Server(index, uuid, name)
end

function SBFMCommands:saveRefresh()
    SaveRefreshCmd:send2Server()
end

function SBFMCommands:miniMap()
    MiniMapCmd:send2Server()
end

function SBFMCommands:getRank()
    RankCmd:send2Server()
end

function SBFMCommands:getReward(rwdIdx)
    RewardCmd:send2Server(rwdIdx)
end

return SBFMCommands
