local SkyTreeController = class("SkyTreeController")
local SkyTreeInstance = nil

local SkyTreeInstance = SkyTreeInstance or nil
function SkyTreeController.getInstance()
	if SkyTreeInstance == nil then
		SkyTreeInstance = SkyTreeController.new()
	end
	SkyTreeInstance:init()
	return SkyTreeInstance
end

function SkyTreeController:init()
	if self.m_init then
		return
	end

	if not ActivityController.getInstance():isActivityOpenWithTime(self.m_id) then
		return
	end

    self.m_treeInfoList = {}
	self.m_LevelDes = {}
	self.m_currentTreeIndex = -1
	self.m_id = "57718"
	self.m_currentDonateNum = 0

	local para1 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.m_id, "para1")
	if not para1 then
		return
	end

	local arrayTree = string.split(para1, "|")
	for i,v in ipairs(arrayTree) do
		local array = string.split(v, ";")
		local treeInfo = {}
		treeInfo.icon = array[1]
		treeInfo.bigIcon = array[2]
		treeInfo.name = array[3]
		treeInfo.des = array[4]
		treeInfo.isSelect = false
		table.insert(self.m_treeInfoList, treeInfo)
	end

	local para2 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.m_id, "para2")
	if not para2 then
		return
	end
	
	local arrayDes = string.split(para2, "|")
	for i,v in ipairs(arrayDes) do
		local array = string.split(v, ";")
		self.m_LevelDes[tonumber(array[1])] = array[2]
	end

	-- self:reqInfoData()
	gNotifierCenter:listen("msg_BPScore_check", self.checkBPScore, self)

	self.m_init = true
end

function SkyTreeController:checkBPScore()
	print("my log SkyTreeController check...")
	gNotifierCenter:trigger("msg_send_checkBPScore_ret", false)
end

function SkyTreeController:getTreeInfoData()
	return self.m_treeInfoList
end

function SkyTreeController:getCurrentTreeIndex()
    return self.m_currentTreeIndex
end

function SkyTreeController:isSelectTree()
    return self.m_currentTreeIndex ~= -1
end

function SkyTreeController:setCurrentTree(idx)
    for i,v in ipairs(self.m_treeInfoList) do
		v.isSelect = false
	end
	if idx > 0 then
		self.m_treeInfoList[idx].isSelect = true
		self.m_currentTreeIndex = idx
	else
		self.m_currentTreeIndex = -1
	end
end

-- 必须实现的函数，按钮显示
function SkyTreeController:checkOpen()
    if isCrossServerNow() then
		return false
	end

    if CCCommonUtilsForLua:isFunOpenByKey("sky_tree") and ActivityController.getInstance():isActivityOpenWithTime(self.m_id) and ActivityConditionSystem.getInstance():checkOpen("BPScore","57667") then
        return true
    end

    return false
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function SkyTreeController:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function SkyTreeController:createView(viewSize)
	local view = Drequire("game.WelfareIntegrate.SkyTree.SkyTreeView"):create(self.m_id, viewSize)
    return view
end

-- 必须实现的函数：名字
function SkyTreeController:getObjName()
    return getLang("52665760")
end

-- 必须实现的函数:图片
function SkyTreeController:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "SkyTree_face")
    local icon = "SkyTree_enterIcon.png"
	local scale = 0.6
	local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
        tpic:setPosition(-5,0)
		tpic:setScale(scale)
    end
    return tpic
end

function SkyTreeController:getRedDotNum( actId )
    local redNum = 0
    return redNum
end

function SkyTreeController:isOpen()

end

function SkyTreeController:getStrArray()
	if self.xmlData then
		return self.xmlData
	end
	local para1 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", "57667", "para1")
    self.xmlData = string.split(para1,"|")
	return self.xmlData
end

function SkyTreeController:reqInfoData(callback)
    utils.requestServer('skyTree.data', nil, nil, function ( tbl )
		if not self.m_treeReward then
			self.m_treeReward = {}
			if tbl.reward then
				for i,v in ipairs(tbl.reward) do
					local info = {}
					info.type = v.type
					info.rewards = {}
					table.insert(info.rewards, v.waterReward)
					local reward = {
						rewards = {}
					}
					for k,v2 in ipairs(v.levelReward) do
						table.insert(reward.rewards, v2.rewardId)
					end
					table.insert(info.rewards, reward)
					table.insert(info.rewards, v.fruitsReward)
					table.insert(self.m_treeReward, info)
				end
			end
		end
		self:setInfoData(tbl)
		CCSafeNotificationCenter:postNotification("SkyTreeView:reqInfoDataCallback")
    end ,nil)
end

function SkyTreeController:reqChooseSeed(index, callback)
	if index < 0 then
		return
	end
	utils.requestServer('skyTree.chooseSeed', {{"type",CCInteger:create(index)}}, nil, function ( tbl )
		self:setInfoData(tbl)
		callback()
    end ,nil)
end

function SkyTreeController:setInfoData(tbl)
	if tbl.type == "0" then
		self.m_currentTreeIndex = -1
	else
		local index = tonumber(tbl.type)
		self.m_currentTreeIndex = index
	end
	self.m_level = tonumber(tbl.level)
	self.m_needTimes = tonumber(tbl.needTimes)
	self.m_currentTimes = tonumber(tbl.currentTimes)
	self.m_wed = tonumber(tbl.wed)
	self.m_needWed = tonumber(tbl.needWed)
	self.m_needTimes = tonumber(tbl.needTimes)
	self.m_currentTimes = tonumber(tbl.currentTimes)
	self.m_fruitsStatus = tonumber(tbl.fruitsStatus)
	self.m_donateNum = tonumber(tbl.donateNum)
	self.m_donateTimes = tonumber(tbl.donateTimes)
	self.m_donateTimesMax = tonumber(tbl.donateTimesMax)
	self.m_canGetWed = tonumber(tbl.canGetWed)
	if tbl.notDonateItem then
		self.m_notDonateItem = {}
		for i,v in ipairs(tbl.notDonateItem) do
			self.m_notDonateItem[tonumber(v)] = true
		end
	end
end

function SkyTreeController:isHarvestFruits()
	return self.m_fruitsStatus == 0
end

function SkyTreeController:isDonateFull()
	return self.m_currentDonateNum >= self.m_donateNum
end

function SkyTreeController:getCanDonateNum()
	return self.m_donateNum - self.m_currentDonateNum
end

function SkyTreeController:isCanDonate()
	return self.m_donateTimes < self.m_donateTimesMax
end

function SkyTreeController:reqWater(callback)
	utils.requestServer('skyTree.water', nil, nil, function ( tbl )
		self:setInfoData(tbl)
		callback(tbl)
    end ,nil)
end

function SkyTreeController:reqHarvestFruits(callback)
	utils.requestServer('skyTree.harvestFruits', nil, nil, function ( tbl )
		self:setInfoData(tbl)
		callback(tbl)
    end ,nil)
end

function SkyTreeController:reqDonate(donateItem, callback)
    utils.requestServer( 'skyTree.donate', 
            {{"donateItem",CCString:create(donateItem)}}, nil, function ( tbl )
                self:setInfoData(tbl)
                --提示捐献成功
                LuaController:flyHint("", "", getLang("164116")) 
				callback()
            end ,nil)

end

function SkyTreeController:purge()
	gNotifierCenter:ignore("msg_BPScore_check", self.checkBPScore, self)
end

return SkyTreeController