--[[ 
    流亡者之塔控制类
    2019.4.8    Awen
 ]]
local ReviveController = class("ReviveController")

local PROP_NORMAL = 200066
local PROP_TIME = 212068

local __instance = nil
function ReviveController.getInstance()
	if nil == __instance then
		__instance = ReviveController.new()
	end
	return __instance	
end

-- item
function ReviveController:initConfig(dict)
    if dict == nil then
		return
	end
	local params = dict:objectForKey("graveyard")

    if params then
        local tbl = dictToLuaTable(params)
		self.v_reviveAllCost = tonumber(tbl.k5) or 0 --全部召回需要消耗的蜡烛数量
	end
end

-- 打开开启界面
function ReviveController:openView(params)
    local view = Drequire("game.revive2.ReviveOpenView"):create(params)
    PopupViewController:addPopupInView(view)
end

-- 打开主界面
function ReviveController:openMainView()
    local view = Drequire("game.revive2.ReviveView"):create()
    PopupViewController:addPopupInView(view)
end

-- 获取蜡烛数量，type nil：全部 0：普通蜡烛   1：限时蜡烛
function ReviveController:getPropCount(type)
    local _num = 0

    -- 普通蜡烛数量
    if type == nil or type == 0 then
        _num = _num + getToolCount(PROP_NORMAL)
    end
    -- 限时蜡烛数量
    if type == nil or type == 1 then
        _num = _num + getToolCount(PROP_TIME)
    end

    return _num
end

-- --------------------------------------
--[[ 获取信息消息 ]]
local ReviveInfoCmd = class("ReviveInfoCmd", LuaCommandBase)
function ReviveInfoCmd.req()
    Dprint("ReviveController: ReviveInfoCmd.req")
	local ret = ReviveInfoCmd.new()
	ret:initWithName("cemetery.get.info")
	ret:send()
end

function ReviveInfoCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("ReviveController: ReviveInfoCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    ReviveController.getInstance():ackInfo(flag)
	return true
end

-- 请求信息
function ReviveController:reqInfo(isInit)
    if isInit == nil or self.isInit == nil then
        ReviveInfoCmd.req()
        self.isInit = true
    end
end

-- 接收信息数据
function ReviveController:ackInfo(data)
    self.v_data = data
    CCSafeNotificationCenter:postNotification("ReviveOpenView:refreshView")
    CCSafeNotificationCenter:postNotification("ReviveView:refreshView")
end

-- 判断是否开启
function ReviveController:isOpen()
    if CCCommonUtilsForLua:isFunOpenByKey("graveyard") and CCCommonUtilsForLua:isFunOpenByKey("revive2_fun_new") then
        local _time = self:getCD("beforOpen", 0)
        return _time < getTimeStamp()
    end
    return false
end

-- 获取个人空间数据
function ReviveController:getPersonalData(key, default)
    if self.v_data and self.v_data.userCemetery then
        if key == "userCemeteryRemain" then     --个人空间待复活
            return self.v_data.userCemetery.userCemeteryRemain
        elseif key == "userCemeteryRecalled" then --个人已复活信息
            return self.v_data.userCemetery.userCemeteryRecalled
        elseif key == "kingdomCemeteryRemain" then --王国里自己的死兵
            return self.v_data.userCemetery.kingdomCemeteryRemain
        elseif key == "deadsum" then
            return tonumber(self.v_data.userCemetery.deadsum) or default or 0
        elseif key == "userPubDeadNum" then --王国空间中个人可复活总数
            return tonumber(self.v_data.userCemetery.userPubDeadNum) or default or 0
        elseif key == "needcontributionvalue" then
            return tonumber(self.v_data.userCemetery.needcontributionvalue) or default or 0
        elseif key == "contributionvalue" then
            return tonumber(self.v_data.userCemetery.contributionvalue) or default or 0
        elseif key == "useitemsum" then     --使用总道具
            return tonumber(self.v_data.userCemetery.useitemsum) or default or 0
        elseif key == "freenum" then
            return tonumber(self.v_data.userCemetery.freenum) or default or 0
        elseif key == "revivesumthistime" then  --下次复活士兵总数
            return tonumber(self.v_data.userCemetery.revivesumthistime) or default or 0
            
        else
            return self.v_data.userCemetery
        end
    end
    return default
end

-- 获取王国空间数据
function ReviveController:getKingdomData(key, default)
    if self.v_data and self.v_data.kingdomCemetery then
        if key == "revivestat" then             --王国状态
            return tonumber(self.v_data.kingdomCemetery.revivestat) or default or 0
        elseif key == "totalcontribution" then  --捐献总数
            return tonumber(self.v_data.kingdomCemetery.totalcontribution) or default or 0
        elseif key == "needcontributionsum" then    --需要贡献总数
            return tonumber(self.v_data.kingdomCemetery.needcontributionsum) or default or 0
        else
            return self.v_data.kingdomCemetery
        end
    end
    return default
end

-- 获取CD数组
function ReviveController:getCD(key, default)
    if self.v_data and self.v_data.countDown then
        if key == "beforOpen" then
            return (tonumber(self.v_data.countDown.beforOpen) or default or 0) / 1000
        elseif key == "nextBlessTime" then
            return (tonumber(self.v_data.countDown.nextBlessTime) or default or 0) / 1000
        else
            return self.v_data.countDown
        end
    end
    return default
end

-- 获取活动数据
function ReviveController:getActivity(key, default)
    if self.v_data and self.v_data.activity then
        if key == "st" then
            return tonumber(self.v_data.activity.st) or default or 0
        elseif key == "et" then
            return tonumber(self.v_data.activity.et) or default or 0   
        else
            return self.v_data.activity
        end
    end
    return default    
end

-- --------------------------------------
--[[ 捐献蜡烛 ]]
local ReviveCmd = class("ReviveCmd", LuaCommandBase)
-- num1：限时蜡烛数量 num2：普通蜡烛数量
function ReviveCmd.req(num1, num2)
	local ret = ReviveCmd.new()
    ret:initWithName("cemetery.newcontrbute")
    ret:putParam("sItemNum", CCInteger:create(num1))
    ret:putParam("itemNum", CCInteger:create(num2))
	ret:send()
end

function ReviveCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end

    local costItem = atoi(flag.infoDic.sItemNum)
    if costItem > 0 then
        local tinfo = ToolController:call("getToolInfoForLua", PROP_TIME)
        if tinfo then
            tinfo:call("setCNT", tinfo:call("getCNT") - costItem)
        end
    end
    costItem = atoi(flag.infoDic.itemNum)
    if costItem > 0 then
        local tinfo = ToolController:call("getToolInfoForLua", PROP_NORMAL)
        if tinfo then
            tinfo:call("setCNT", tinfo:call("getCNT") - costItem)
        end
    end

    ReviveController.getInstance():ackRevive(flag)
	return true
end

-- num1：限时蜡烛数量 num2：普通蜡烛数量
function ReviveController:reqRevive(costCount)
    local _cost = atoi(costCount)
    local _num1 = 0
    local _num2 = 0

    local _haveNum1 = getToolCount(PROP_TIME)
    local _haveNum2 = getToolCount(PROP_NORMAL)
    if _haveNum1 + _haveNum2 >= _cost then
        if _haveNum1 >= _cost then
            _num1 = _cost
        elseif _haveNum1 >= 0 then
            _num1 = _haveNum1
            _num2 = _cost - _num1
        end
        ReviveCmd.req(_num1, _num2)
    else
        local tInfo = ToolController:call("getToolInfoByIdForLua", PROP_NORMAL)
        local _tempTxt = getLang("145029", tInfo:call("getName"), 0.3) --145029={0}不足！
        LuaController:flyHint("", "", _tempTxt)

        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(PROP_NORMAL))
        PopupViewController:call("addPopupView", view)
    end
end

function ReviveController:ackRevive(data)
    if data.userCemetery then
        self.v_data.userCemetery = data.userCemetery       
    end
    if data.kingdomCemetery then
        self.v_data.kingdomCemetery = data.kingdomCemetery
    end
    if data.nextBlessTime then
        self.v_data.countDown.nextBlessTime = data.nextBlessTime
    end
    CCSafeNotificationCenter:postNotification("ReviveView:refreshView")
end

-- --------------------------------------
--[[ 免费捐献 ]]
local ReviveFreeCmd = class("ReviveFreeCmd", LuaCommandBase)
function ReviveFreeCmd.req()
    Dprint("ReviveController: ReviveFreeCmd.req")
	local ret = ReviveFreeCmd.new()
    ret:initWithName("cemetery.revivefree")
	ret:send()
end

function ReviveFreeCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end

    -- dump(flag, "ReviveController: ReviveFreeCmd:handleReceive")
    ReviveController.getInstance():ackReviveFree(flag)

	return true
end

-- 请求免费捐献
function ReviveController:reqReviveFree()
    ReviveFreeCmd.req()
end

function ReviveController:ackReviveFree(data)
    if data.nextBlessTime then
        self.v_data.countDown.nextBlessTime = data.nextBlessTime
    end
    self:ackRevive(data)
end

-- --------------------------------------
--[[ 召回 ]]
local ReviveBackCmd = class("ReviveBackCmd", LuaCommandBase)
function ReviveBackCmd.req()
	local ret = ReviveBackCmd.new()
    ret:initWithName("cemetery.player.click.revive")
	ret:send()
end

function ReviveBackCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("ReviveController: ReviveBackCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end

    -- dump(flag, "ReviveController: ReviveBackCmd:handleReceive")
    ReviveController.getInstance():ackRevive(flag)
	return true
end

-- 请求召回
function ReviveController:reqReviveBack()
    ReviveBackCmd.req()
end

-- --------------------------------------
--[[ 全部召回 ]]
local ReviveAllBackCmd = class("ReviveAllBackCmd", LuaCommandBase)
function ReviveAllBackCmd.req()
	local ret = ReviveAllBackCmd.new()
    ret:initWithName("cemetery.revivequick")
	ret:send()
end

function ReviveAllBackCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end

    ReviveController.getInstance():ackRevive(flag)
	return true
end

-- 请求全部召回
function ReviveController:reqReviveAllBack()
    ReviveAllBackCmd.req()
end

-- --------------------------------------
--[[ 赐福 ]]
local ReviveBlessCmd = class("ReviveBlessCmd", LuaCommandBase)
function ReviveBlessCmd.req()
	local ret = ReviveBlessCmd.new()
    ret:initWithName("cemetery.bless")
	ret:send()
end

function ReviveBlessCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end

    -- dump(flag, "ReviveController: ReviveBlessCmd:handleReceive")
    ReviveController.getInstance():ackRevive(flag)
	return true
end

-- 请求赐福
function ReviveController:reqReviveBless()
    ReviveBlessCmd.req()
end

-- --------------------------------------
--[[ 获取复活历史 ]]
local ReviveHistoryCmd = class("ReviveHistoryCmd", LuaCommandBase)
function ReviveHistoryCmd.req()
	local ret = ReviveHistoryCmd.new()
	ret:initWithName("cemetery.extrahistory")
	ret:send()
end

function ReviveHistoryCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end

    CCSafeNotificationCenter:postNotification("ReviveViewHistorySoldiers:refresh", params)
	return true
end

function ReviveController:reqHistory()
    ReviveHistoryCmd.req()
end


-- --------------------------------------
--[[ 获取排行榜 ]]
local ReviveRankCmd = class("ReviveRankCmd", LuaCommandBase)
-- type|int|排行类型的参数，0代表使用物品数量排行，1代表死兵数量排行
function ReviveRankCmd.req(type)
	local ret = ReviveRankCmd.new()
	ret:initWithName("cemetery.get.ranking")
    ret:putParam("type", CCString:create(tostring(type)))
	ret:send()
end

function ReviveRankCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    if (type(flag) == "boolean") then
        return flag
    end

    CCSafeNotificationCenter:postNotification("ReviveRankView:refresh", params)
	return true
end

function ReviveController:reqRank(type)
    ReviveRankCmd.req(type)
end


return ReviveController