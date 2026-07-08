local MineralDepositsController = class("MineralDepositsController")

-- 1. 界面在初始化和收到 MSG_FESTIVAL_ACTIVITIES_DATA 通知时更新 UI
-- 2. 通过 getData 获取活动数据，没有数据时返回 nil


-- 新的迁移 复制 FestivalActivitiesMonsterController 如舍弃之前可完全删除 
-------------------------------- cmd begin --------------------------------

local MineralDepositsSverver = class("MineralDepositsSverver", LuaCommandBase)
function MineralDepositsSverver.create(activityId)
	local ret = MineralDepositsSverver.new()
	ret:initWithName("festivalview.data")
	ret:putParam("activityId", CCString:create(activityId))
	return ret
end

function MineralDepositsSverver:handleReceive(dict)
	local tbl, params = self:parseMsg(dict, true)
	if type(tbl) == "boolean" then
		return tbl
	end
	MineralDepositsController.getInstance():parseData(tbl, params)
end

-------------------------------- cmd end --------------------------------

local MineralDepositsControllerInstance = MineralDepositsControllerInstance or nil
function MineralDepositsController.getInstance()
	if MineralDepositsControllerInstance == nil then
		MineralDepositsControllerInstance = MineralDepositsController.new()
	end
	return MineralDepositsControllerInstance
end

function MineralDepositsController:ctor()
	self.m_data = {}
	self.activityId = "57684"
end

function MineralDepositsController:reqData(activityId)
  	
end


function MineralDepositsController:isCrossServerNow( )
    local cross = GlobalData:call("getPlayerInfo"):getProperty("crossFightSrcServerId")
    if cross and cross ~= -1 then
        return true
    end
    return false
end

function MineralDepositsController:getData(activityId)
	local tblData = self.m_data[tostring(activityId)]
	if tblData then
		return tblData
	else
		return nil
	end
end

function MineralDepositsController:getRedDotNum(activityId)
	local redDotNum = 0
	local data = self:getData(activityId)
	if data then
		for _, v in pairs(data) do
			if type(v) == "table" and v.state == "2" then
				redDotNum = redDotNum + 1
			end
		end
	end
	return redDotNum
end

function MineralDepositsController:parseData(tbl, params)
	local dict = CCDictionary:create()
	dict:setObject(CCString:create(activityId), "activityId")
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
	CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT", dict)
end

function MineralDepositsController:parseReward(tbl, params)
	-- local activityId = tbl.infoDic.activityId
	-- if not activityId or activityId == "" then
	-- 	return
	-- end

	-- if tbl.reward then
	-- 	local allRewards = {}
	-- 	for k, v in pairs(tbl.reward) do
	-- 		allRewards[#allRewards + 1] = v
	-- 	end
	-- 	createTableFlyReward(allRewards)
	-- end

	-- self:reqData(activityId)
end
function MineralDepositsController:reqUIData(actId)
--	local festivalCtr = require("game.FestivalActivities.FestivalActivitiesController").getInstance()
	--if festivalCtr:isActivityOpenById(actId) then
	--	self:reqData(actId)
	--end
end


--日常奖励入口需要实现方法
function MineralDepositsController:getViewKey()
    -- 活动的key
    return "MineralDepositsController"
end

function MineralDepositsController:checkOpen()
	
	
	local open = ActivityController.getInstance():isOpenWelfareByKey(self.activityId,'dunhuang_treasures')	
	if open then
		if not self.m_getData then
			self.m_getData = true
			self:reqData(self.activityId)
		end
	end
    return open
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function MineralDepositsController:getTipsCount()
    -- if self.todayLeftCount > 0 and self.leftGiftCount > 0 and self.codeTime <= 0 then
	-- 	return 1
	-- end
    return 0
end

-- 必须实现的函数，创建对应页面
function MineralDepositsController:createView(viewSize)
    local view = Drequire("game.WelfareIntegrate.MineralDeposits.MineralDepositsNode"):create(self.activityId, viewSize)
    return view
end

-- 必须实现的函数
function MineralDepositsController:getObjName()
--    local festival_info =  string.split(CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "festival_info"),"|")
     local festival_info =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "name")

	 Dprint("festival_info = ",festival_info)
    if festival_info and  festival_info ~= "" then
        return getLang(festival_info)
    else
        return ''
    end
end

-- 必须实现的函数
function MineralDepositsController:getObjIcon()

	local headName  =   CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId,"para1")
        
	local  resourceName  =(headName  and headName ~= "")  and headName.."_face" or "DunhuangTreasures_face"
    CCLoadSprite:call("loadDynamicResourceByName", resourceName)

    local  pic  = (headName  and headName ~= "")  and headName.."_Icon.png" or "DunhuangTreasures_Icon.png"

	Dprint("pic = ",pic)
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(pic)
    return tpic
end

return MineralDepositsController