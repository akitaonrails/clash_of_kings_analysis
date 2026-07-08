-- 英雄觉醒试炼主界面
local VampireMainView = class("VampireMainView",
	function()
		return PopupBaseView:create()
	end
)
VampireMainView.__index = VampireMainView

function VampireMainView:create()
	-- CCLoadSprite:call("doResourceByCommonIndex", 509, true)
	CCLoadSprite:call("loadDynamicResourceByName", "science")
	CCLoadSprite:call("loadDynamicResourceByName", "VampireBoss_face")
	local view = VampireMainView.new()
	utils.getExtendClass( "Template_ui" ):create(view,"VampireMainView.ccbi",1,nil,true,{
		"onPopupReturnClick", "onMarchClick", "onRankClick", "onThroneClick", "onQueryRewardClick", "onClickTips"}
	)
	if view:initView() then
		return view
	else
		return nil
	end
end

function VampireMainView:initView()
	local winSize = cc.Director:getInstance():getIFWinSize()
	if winSize.height > 1136 then
		local offset = (winSize.height - 1136)/3
		self.ui.m_middleBg:setPositionY(self.ui.m_middleBg:getPositionY() - offset)
		self.ui.m_nomalInfoMiddleNode:setPositionY(self.ui.m_nomalInfoMiddleNode:getPositionY() - offset)
		local contentSize = self.ui.m_infoBg:getContentSize()
		self.ui.m_infoBg:setContentSize(cc.size(contentSize.width, contentSize.height + offset))
		self.ui.m_nextBossCommingLbl:setPositionY(self.ui.m_nextBossCommingLbl:getPositionY() - offset)
	end
	self.m_ctrl = require("game.Vampire.VampireBossController").getInstance()
	gNotifierCenter:listen(self.m_ctrl.m_refreshDataKey, self.onGetDataBack, self)
	self.ui.m_otherStateNode:setVisible(false)
	local data = CCCommonUtilsForLua:getPropDictByIdGroup("data_config", "acitvity_vampirecoming")
	-- dump(data, "initView data is:")
	return true
end

function VampireMainView:initBossShow()
	-- local 
	local pos = tonumber(self.m_data.pointId) or 0
	local point = WorldController:call("getPointByIndex", pos)
	local pStr = getLang("52515222", point.x, point.y)
	self.ui.m_posLbl:setString(pStr)
	local skillPic = CCLoadSprite:createSprite("general53588_skill_3.png")
	self.ui.m_skillPic:addChild(skillPic)
end

function VampireMainView:initBossInfo()
	-- dump("VampireMainView:initBossInfo ~```````11111111")
	local weekKey = tostring(10200603 + tonumber(self.m_data.activityWeek))
	self.ui.m_titleTxt:setString(getLang(weekKey))
	-- 顶部
	self.ui.m_pBossFigureNode:removeAllChildren()
	self.ui.m_nomalInfoTopNode:setVisible(true)
	local stateType = self.m_data.stateType
	if stateType == 1 then
		self:createCurBossSpine()
		self.ui.m_bossStatusLbl:setString(getLang("52515223"))
		self.ui.m_bossStatusLbl:setColor(cc.c3b(255, 255, 255))
		self.ui.m_bossNumLbl:setString(getLang("52515225", tostring(self.m_data.curArmyNum), tostring(self.m_data.maxArmyNum)))
		utils.attachCDForLabel( self.ui.m_bossLeftTimeLbl, self.m_data.stateEndTime,nil,nil,nil,'182078' )
		
		local config = self.m_ctrl:getDataConfig()
		self.ui.m_skillResumeTitle:setString(getLang("52515228", self.m_data.cd, self.m_data.skillPara))
	elseif stateType == 2 then
		-- self.ui.m_bossStatusLbl:setString(getLang("52515234"))		--进攻王座中
		self.ui.m_otherStateNode:setVisible(true)
		self:initAttackThroneInfo()
		self:createCurBossSpine()
	else
		self.ui.m_nomalInfoMiddleNode:setVisible(false)
		self.ui.m_bossStatusLbl:setColor(cc.c3b(255, 0, 0))
		self.ui.m_bossStatusLbl:setString(getLang("52515254"))
		utils.attachCDForLabel( self.ui.m_bossLeftTimeLbl, self.m_data.stateEndTime,nil,nil,nil,'52515255' )
		self.ui.m_nextBossCommingLbl:setString(getLang("52515256"))
		self.ui.m_nextBossCommingLbl:setVisible(true)
		local bossPic = CCLoadSprite:createSprite("vampireboss_bg02.png")
		self.ui.m_pBossFigureNode:addChild(bossPic)
	end

	-- 中部
	self.ui.m_skillTitle:setString(getLang("52515226"))
	self.ui.m_skillDesc:setString(getLang("52515227"))

	
	-- 底部按钮
	self.ui.m_marchNameLbl:setString(getLang("4200146"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_rankBtn, getLang("132392"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_throneBtn, getLang("52515239"))
	self:updateBtnShow()

	self.ui.m_lblSubTitle1:setString(getLang("52515233", self.m_data.score))
end

function VampireMainView:createCurBossSpine()
	if self.m_data == nil then
		return nil
	end
	local m_isRenma = true
	local jsonFile = "Spine/World/rm.json"
	local atlasFile = "World/World_3.atlas"
	if DynamicResourceController2:call("checkDynamicResource", "worldboss")  then
		local m_BossId = self.m_data.bossId
		local jsonName = CCCommonUtilsForLua:getPropByIdGroup("worldboss", m_BossId, "monster_update")
		local fileUtils = cc.FileUtils:getInstance()
		local wirtePath = fileUtils:getWritablePath()
		local jsonTempFile = string.join("", wirtePath, "dresource/", jsonName, ".json")
		local atlasName = CCCommonUtilsForLua:getPropByIdGroup("worldboss", m_BossId, "atlas")
		local atlasTempFile = string.join("", wirtePath, "dresource/", atlasName, ".atlas")

	 	if fileUtils:isFileExist(jsonTempFile) and fileUtils:isFileExist(atlasTempFile) then
			m_isRenma = false;
			jsonFile = jsonTempFile
			atlasFile = atlasTempFile
		end
	end
	
	local animationObj = IFSkeletonAnimation:call("create", jsonFile, atlasFile)
	if animationObj then 
		animationObj:setToSetupPose()
		animationObj:setAnimation(0, "dj", true) --初始状态都是待机
		animationObj:setScale(0.85)
	end
	self.ui.m_pBossFigureNode:addChild(animationObj)
	if m_isRenma then
		animationObj:setPositionY(-100)
	else
		animationObj:setPosition(cc.p(0, -140))
	end
end

function VampireMainView:initAttackThroneInfo()
	local data = self.m_data
	if data.winType == 0 then
		self.ui.m_otherStateNode:setVisible(false)
		self.ui.m_bossStatusLbl:setString(getLang("52515234"))		--进攻王座中
		self.ui.m_bossStatusLbl:setColor(cc.c3b(255, 0, 0))
		
		if data.curWave < data.maxWave then
			self.ui.m_bossLeftTimeLbl:setString(getLang("52515235", tostring(data.maxWave - data.curWave), tostring(data.maxWave)))
			utils.attachCDForLabel( self.ui.m_bossNumLbl, self.m_data.nextWaveTime,nil,nil,nil,'52515237' )
		else
			self.ui.m_bossLeftTimeLbl:setString(getLang("52515242"))
			self.ui.m_actStateLbl:setColor(cc.c3b(255, 0, 0))
		end
		if data.failWaveNum ~= 0 then
			self.ui.m_actStateLbl:setString(getLang("52515238"))	-- 52515238=吸血鬼正在进攻王座，连续失守两次，则领主们防守失败。
		else
			self.ui.m_actStateLbl:setString(getLang("52515241"))	-- 52515241=坚持住！这是最后一波进攻了，若是王座失守了那就失败了！
		end
	else
		self.ui.m_nomalInfoTopNode:setVisible(false)
		self.ui.m_nomalInfoMiddleNode:setVisible(false)
		self.ui.m_queryRewardLbl:setString(getLang("52515236"))
		if data.winType == 1 then
			self.ui.m_stateLosePic:setVisible(false)
			self.ui.m_otherStateLbl1:setString(getLang("52515247"))		-- 52515247=成功击退了吸血鬼的进攻
			self.ui.m_otherStateLbl2:setString(getLang("52515248"))		-- 52515248=领主，我们胜利了！请尽情的欢呼吧，同时准备迎接未来更大的挑战吧。
		else
			self.ui.m_stateWinPic:setVisible(false)
			self.ui.m_otherStateLbl1:setString(getLang("52515244", data.curWave - 1))
			self.ui.m_otherStateLbl2:setString(getLang("52515245"))
		end
		
	end
end

function VampireMainView:updateBtnShow()
	local state = self.m_data.stateType
	if state == 2 then
		if self.m_data.winType == 0 then
			self.ui.m_rankBtn:setVisible(true)
			self.ui.m_marchNode:setVisible(false)
			self.ui.m_throneBtn:setVisible(true)
			self.ui.m_rankBtn:setPositionX(460)
		else
			self.ui.m_rankBtn:setVisible(true)
			self.ui.m_marchNode:setVisible(false)
			self.ui.m_throneBtn:setVisible(false)
			self.ui.m_rankBtn:setPositionX(320)
		end
	elseif state == 3 then
		self.ui.m_rankBtn:setVisible(true)
		self.ui.m_marchNode:setVisible(false)
		self.ui.m_throneBtn:setVisible(false)
		self.ui.m_rankBtn:setPositionX(320)
	else
		self.ui.m_rankBtn:setVisible(true)
		self.ui.m_marchNode:setVisible(true)
		self.ui.m_throneBtn:setVisible(false)
		self.ui.m_rankBtn:setPositionX(460)
		local totalNum = self.m_data.attackLimit
		local curNum = self.m_data.attackLimit - self.m_data.curAttackNum

		if curNum >= tonumber(totalNum) then
			self.ui.m_marchBtn:setEnabled(false)
		else
			self.ui.m_marchBtn:setEnabled(true)
		end
		local txt = string.join("", tostring(curNum), "/", tostring(totalNum))
		self.ui.m_marchTipLbl:setString(txt)
		local config = self.m_ctrl.m_dataConfig
		self.ui.m_marchResumeLbl:setString(getLang("52515257", config.recoverTime, config.recoverCount))
		self.ui.m_actStateLbl:setString(getLang("52515229"))
	end
end

-- 创建进度奖励显示
function VampireMainView:createScoreRewardView()
	self.ui.m_rewardNode:removeAllChildren()
	local data = self:getScoreRewardData()
	if data and #data > 0 then
		local view = Drequire("game.CommonPopup.CommonProgressView").create(data, 600)
		if view then
			self.ui.m_rewardNode:addChild(view)
		end
	end
end

function VampireMainView:onGetDataBack()
	self.m_data = self.m_ctrl:getBossInfoData()
	dump(self.m_data, "self.m_data is:")
	self.marchNum = atoi(self.m_data.marchNum)
	if table.isNilOrEmpty(self.m_data) then
		return
	end

	self:initBossInfo()
	self:initBossShow()
	self:updateBtnShow()
	self:createScoreRewardView()
end


function VampireMainView:getScoreRewardData()
	self.curPro = self.m_data.score
	local scoreTbl = self.m_data.scoreTbl
	self.maxPor = scoreTbl[#scoreTbl].score
	local data = {}
	for k, v in ipairs(scoreTbl or {}) do
		if self.curPro >= atoi(v.score) and v.state == "0" then
			v.state = "2"
		end
		data[#data+1] = {reward=v.rewardId, state=v.state, target=atoi(v.score), rewardIndex=k, curPro=self.curPro, maxPro=self.maxPro}
	end

	local function sortfunc(a,b)
		return tonumber(a.target) < tonumber(b.target) 
	end

	if data and #(data) > 0 then
		table.sort(data, sortfunc)
		local len = #(data)
		for i = 1, len do --插入bottom数据
			data[i].getRewardFunc = function()
				utils.requestServer('vampire_comping.reward', 
					{{"score", CCInteger:create(data[i].target)}}, nil, function ( tbl )
							if tbl.rewardArr then
								local allRewards = {}
								for k, v in pairs(tbl.rewardArr) do
									allRewards[#allRewards + 1] = v
								end
								createTableFlyReward(allRewards)
							end
					end )
			end
			if i == 1 then
				data[1].bottom = "0"
			else
				data[i].bottom = data[i - 1].target
			end
		end
	end
	return data
end


function VampireMainView:onEnter()
	UIComponent:call("showPopupView", 1)
	self.m_ctrl:reqSeverBossInfo()
	if self.m_data then
		local weekKey = 10200603 + tonumber(self.m_data.activityWeek)
		self:setTitleName(getLang(weekKey))
	end
end

function VampireMainView:onExit()
	-- dump("VampireMainView:onExit `~~~~~~~~")
end

function VampireMainView:onCleanup()
	-- dump("VampireMainView:onCleanup `~~~~~~~~")
	gNotifierCenter:ignoreScope(self)
end

function VampireMainView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

function VampireMainView:onPosClick()
	-- dump("VampireMainView:onPosClick ~~~~~~~")
	local pos = tonumber(self.m_data.pointId) or 0
	local point = WorldController:call("getPointByIndex", pos)
	WorldMapView:call("gotoTilePoint", point)
end

function VampireMainView:onMarchClick()
	if self.m_data.curArmyNum <= 0 then
		LuaController:flyHint("", "", getLang("52515274"))
		return
	end

	local marchNum = 0
	local pointId = self.m_data.pointId
    local function func( marchInfo )
        if marchInfo:getProperty("ownerType") == PlayerType.PlayerSelf 
			and marchInfo:getProperty("marchType") == MarchMethodType.MethodWorldBoss
			and (marchInfo:getProperty("endPointIndex") == pointId or marchInfo:getProperty("startPointIndex") == pointId)
			then
			marchNum = marchNum + 1
            return false
        end
		return true
    end

    local handler = self:registerHandler(func)
    WorldController:call("dumpMarchInfosForLua", handler)

	if marchNum >= self.marchNum  then
		LuaController:flyHint("", "", getLang("52045106"))
		return
	end

	self:onPopupReturnClick()
	WorldController:call("openMarchDeploy", self.m_data.pointId, 1, 0, MarchMethodType.MethodWorldBoss)
end

function VampireMainView:onRankClick()

	local view = Drequire("game.Vampire.VampireRankView"):create()
    PopupViewController:addPopupInView(view)
end

function VampireMainView:onThroneClick()
	self:onPopupReturnClick()
	local point = cc.p(600, 600)
	WorldMapView:call("gotoTilePoint", point)
end

function VampireMainView:onQueryRewardClick()
	-- dump("VampireMainView onQueryRewardClick ")
	if CCLoadSprite:call("loadDynamicResourceByName", "NightCity_face") then
		local view = Drequire("game.Vampire.VampireDefendRewardView").create()
		PopupViewController:addPopupView(view)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
	end
end

function VampireMainView:onClickTips()
	local tbl = {}
    tbl["content"] = getLang("52515272")
    tbl["title"] = getLang("52515221")
    local view = Drequire("game.CommonPopup.CommonPopView"):create(tbl)
    PopupViewController:addPopupView(view)
	UIComponent:call("showPopupView", 1)
end

return VampireMainView
