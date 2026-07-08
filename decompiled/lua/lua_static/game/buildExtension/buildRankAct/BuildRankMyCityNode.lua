--@Description: 城建排行榜个人主页面
--@Author: HanXiaoQiang
--@Date: 2019-07-25 15:57:36

local BuildRankMyCityNode = class("BuildRankMyCityNode",
	function() 
		return cc.Layer:create()
	end
)

local ClassifyCityByLv = {
    [1] = {left=36,right=36} --荣耀6建筑
    ,[2] = {left=35,right=35} --荣耀5建筑
    ,[3] = {left=31,right=34} --荣耀1-4建筑
    ,[4] = {left=26,right=30} --26-30级建筑
    ,[5] = {left=16,right=25} --16-25级建筑
    ,[6] = {left=1,right=15} --1-15级建筑
}

local BuildRankController = require("game.buildExtension.buildRankAct.BuildRankController").getInstance()

function BuildRankMyCityNode:create()
	local view = BuildRankMyCityNode.new()
	Drequire("game.buildExtension.buildRankAct.BuildRankMyCityNode_ui"):create(view, 0)
	if view:initView() then
		return view
	end
end

function BuildRankMyCityNode:initView()
	self.ui.m_head:removeAllChildren()

	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local info_pic      = playerInfo:getProperty("pic")
	local info_picVer   = playerInfo:getProperty("picVer")
	local info_uid      = playerInfo:getProperty("uid")
	local info_picfraId = playerInfo:getProperty("picfraId")
	local headIcon = CCCommonUtilsForLua:call("makeUserHeadIcon", info_uid, info_pic, info_picfraId, info_picVer, 95)

	self.ui.m_head:addChild(headIcon)

	if playerInfo:call("isUseCustomPic") then
	local headImgNode = HFHeadImgNode:call("create")
		headImgNode:call("initHeadImgUrl2", self.ui.m_head, playerInfo:call("getCustomPicUrl"), 1, 100, true, cc.p(0, 0))
	end



	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)

	self:updateUI()

	return true
end

function BuildRankMyCityNode:getHeroQualityNum()
	-- 等级相同时，按品质降序排列（5金色、1橙色、4紫色、3蓝色、2绿色、0白色）
	local upBuildQualityMap = {		
        [1] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum1_1"]},
        [2] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum1_2"]},
        [3] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum1_3"]},
        [4] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum1_4"]},
        [5] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum1_5"]},
        [6] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum1_6"]}
	}

    local downBuildQualityMap = {		
        [1] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum2_6"]},
        [2] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum2_5"]},
        [3] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum2_4"]},
        [4] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum2_3"]},
        [5] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum2_2"]},
        [6] = {["maxNum"] = 0, ["hasNum"] = 0, ["lable"] = self.ui["m_colorNum2_1"]}
	}
    
    local function ClassifyFun(buildInfo)
        if not buildInfo then
            return 0
        end
        local starNum = buildInfo:getProperty("starNum")
        local level = buildInfo:getProperty("level")
        local totalLv = starNum + level
        for k,v in pairs(ClassifyCityByLv) do
            if totalLv >= v.left and totalLv <= v.right then
                return k
            end
        end
        return 0
    end
    local upBuildTbl = {0,0,0,0,0,0}
	local imperialInfos = GlobalData:call("shared"):getProperty("imperialInfo")
    for buildId, buildInfo in pairs(imperialInfos) do
        local pos = ClassifyFun(buildInfo)
        if pos > 0 then
            upBuildTbl[pos] = upBuildTbl[pos] + 1
        end
    end

	for k,v in pairs(upBuildQualityMap) do
		v.lable:setString(tostring(upBuildTbl[k]))
    end
    
    local downBuildTbl = BuildRankController.reconstruction_num
    for k,v in pairs(downBuildTbl or {}) do
        downBuildQualityMap[k].lable:setString(v)
    end

end

function BuildRankMyCityNode:onEnter()
	local function callback() self:updateUI() end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_BUILD_RANK_DATA")
end

function BuildRankMyCityNode:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_BUILD_RANK_DATA")
end

function BuildRankMyCityNode:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function BuildRankMyCityNode:onTouchEnded(x, y)
	
end

function BuildRankMyCityNode:updateUI()
	local rankNum = ""
	if tonumber(BuildRankController.m_myRankNum) < 0 then
		rankNum = getLang("108714")
	else
		rankNum = tostring(BuildRankController.m_myRankNum)
	end
	self.ui.m_rank:setString(getLang("221103", rankNum))	
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local power = playerInfo:getProperty("buildingPower")
    self.ui.m_heroRecruitPoints:setString(getLang("195006", CC_CMDITOA(power)))

	self:getHeroQualityNum()
end

return BuildRankMyCityNode