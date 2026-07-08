local FestivalActivitiesLuckyDogsNode = class("FestivalActivitiesLuckyDogsNode", cc.Node)

local default_ccb_ui = "game.FestivalActivities.FestivalActivitiesLuckyDogsNode_ui"
if require("game.FestivalActivities.FestivalActivitiesController").getInstance():isFestivalUseNewUI2() then
	default_ccb_ui = "game.FestivalActivities.FestivalActivitiesLuckyDogsNode_v2_ui"
end
function FestivalActivitiesLuckyDogsNode:ctor(actId, ccb_ui)
	ccb_ui = ccb_ui or default_ccb_ui
	Drequire(ccb_ui):create(self, 0)
	self.actId = actId
	self:initBase()
	self:reqData()
end

function FestivalActivitiesLuckyDogsNode:create(actId, ccb_ui)
	local node = FestivalActivitiesLuckyDogsNode.new(actId, ccb_ui)
	if node:initNode() then return node end
end

function FestivalActivitiesLuckyDogsNode:initNode( )
	dump("override me")
	
	return true
end

function FestivalActivitiesLuckyDogsNode:initBase()
	CCLoadSprite:call("loadDynamicResourceByName", "HeadIcon")
	self.luckyDogsCtl = Drequire("game.FestivalActivities.FestivalActivitiesLuckyDogsController").getInstance()	
	self.ui.m_picLabel:setString(getLang("4249937"))
	self.ui.m_listTableView:setTouchEnabled(false)
	--小图标
	self.sprIcon = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "icon")
	--背景图片
	self.bgPic = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
	--城堡信息
	self.castleName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para2")
	--说明内容
	self.desLabel = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc_info")
	--奖励说明
	self.rewardLabel = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "desc")
	--跳转活动ID
	self.actIdNext = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "para1")

	self.ui.m_introLabel:setString(getLang(self.rewardLabel)) --4249938=幸运儿奖励
	local _wid = self.ui.m_picLabel:getContentSize().width
	self.ui.m_LuckyIconNode:setPositionX(250 + _wid/2)

	--dump(self.bgPic,"bgPic-------")


	-- 粒子特效
	local tblParticle = {
		{"shengdan_xuanwo_1", 0, 0},
		{"shengdan_lizi", 0, 0},
	}
	for _, v in pairs(tblParticle) do
		local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
		local plistPath = rootPath .. "skinparticle/" .. v[1] .. ".plist"
		local particle = ParticleController:call("createParticleForLua", plistPath)
		if particle then
			particle:setPosition(v[2], v[3])
			self.ui.m_particleNode:addChild(particle)
		end
	end

	self.m_listView = cc.ScrollView:create()
	self.m_listView:setViewSize(self.ui.m_donationDescList:getContentSize())
	self.m_listView:ignoreAnchorPointForPosition(true)
	self.m_listView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_listView:setClippingToBounds(true)
	self.m_listView:setBounceable(true)
	self.ui.m_donationDescList:addChild(self.m_listView)

	self.m_donationDescTxt = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(self.ui.m_donationDescList:getContentSize().width, 0))
	self.m_donationDescTxt:setColor(cc.c3b(184, 172, 132))
	self.m_listView:addChild(self.m_donationDescTxt)	
	self.ui.m_donationDescNode:setVisible(false)
	self:changeBg()
	self:addCastleAvatar()
    

	local  isOpenCountryWar = CCCommonUtilsForLua:isFunOpenByKey("countrywar_lucky_dog")
	dump(isOpenCountryWar,"countrywar_lucky_dog")
	if(isOpenCountryWar) then
		self.ui.m_btnWinningList:setVisible(true)
		self.ui.m_proNode:setVisible(true)
		self.ui.m_nodeWiningList:setVisible(false)
		self.ui.m_labelName:setString(getLang("140351"))
		self.ui.m_labelKingdom:setString(getLang("165845"))
		self.ui.m_labeTurnNum:setString(getLang("500118"))
	end

end

--替换配置背景图
function FestivalActivitiesLuckyDogsNode:changeBg()
	if self.bgPic and self.bgPic ~= "" then
		self.ui.m_bgNode:removeAllChildren()		
		local bg = CCLoadSprite:createSprite(self.bgPic .. ".png")

		if self.actId == "57368" then
           bg:setPosition(ccp(50,30))		
		end

		self.ui.m_bgNode:addChild(bg)

	end
	if self.sprIcon and self.sprIcon ~= "" then
		local frame
		frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(self.sprIcon..".png")
		if frame then
			self.ui.m_LuckyIcon:setSpriteFrame(frame)
		end
	end
	if self.actId == "57346" then
		self.ui.m_LuckyIcon:setScale(0.3)
	else
		self.ui.m_LuckyIcon:setScale(1)
	end

end

--添加要显示的城堡
function FestivalActivitiesLuckyDogsNode:addCastleAvatar()
	--castle="face_hellDogGaoji_show,300,135,1"  name/x/y/缩放
	local function addAvatar(castleInfo, node)
		local tbl = string.split(castleInfo, ",")
		if tbl[1] ~= "" then
			local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(tbl[1])
			node:addChild(avatarShow)
			if tbl[2] then
				avatarShow:setPositionX(tonumber(tbl[2]))
			end
			if tbl[3] then
				avatarShow:setPositionY(tonumber(tbl[3]))
			end
			if tbl[4] then
				avatarShow:setScale(tonumber(tbl[4]))
			end
		end
	end

	if self.actId == "57346" then
	else
		if self.castleName and self.castleName ~= "" then
			local showNode = cc.Node:create()
			self.ui.m_castleNode:removeAllChildren()
			self.ui.m_castleNode:addChild(showNode)
			addAvatar(self.castleName,showNode)			
		end
	end
end

function FestivalActivitiesLuckyDogsNode:showFunc()
	dump("override me")
end

function FestivalActivitiesLuckyDogsNode:onEnter( )
	self.offset = nil
	-- self:updateUI()
	--当前期名单数据返回
	local function callback(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			dump("hxq callback")
			self:updateUI()
		end
	end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_FESTIVAL_ACTIVITIES_DATA")

	local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then rewardId = ref:getCString() end
		if self.m_requestedRewardId and self.m_requestedRewardId == rewardId then
			self.m_requestedRewardId = ""
			self:setReward(rewardId)
		end
	end
	local handler = self:registerHandler(onGetRewardDetailBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")

	--历史期名单请求后的数据返回
	local function callback2(ref)
		local tbl = dictToLuaTable(ref)
		if tbl.activityId == self.actId then
			self:refreshUI()
		end
	end
	local handler = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_LUCKY_DOGS_OLD_DATA")
	if self.entry then self.entry = nil end
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
		self:updateTime(dt)
	end, 1, false))
end

function FestivalActivitiesLuckyDogsNode:onExit( )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_FESTIVAL_ACTIVITIES_DATA")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_LUCKY_DOGS_OLD_DATA")
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end

--首次打开界面后数据刷新
function FestivalActivitiesLuckyDogsNode:updateUI()
	local data = self.luckyDogsCtl:getData(self.actId)
	self.ui.m_particleNode:setVisible(true)
	dump(data,"FestivalActivitiesLuckyDogsNode---data")
	--dump(self.actId,"FestivalActivitiesLuckyDogsNode---self.actId")
	if data then
		local isLuckyDog = data.isLuckyDog		
		self.m_donationDescTxt:setString("")
		if not isLuckyDog then
			self:setSprGray(true)
			self.m_donationDescTxt:setString(getLang("4249934")) -- 4249934=圣诞幸运儿抽奖资格（未激活）\n激活后可在12月25日幸运儿活动中有机会获奖
			if self.actId == "57346" then
				self.m_donationDescTxt:setString(getLang("500049")) -- 500049=未获得资格提示
				self.ui.m_particleNode:setVisible(false)
			end
		else
			self:setSprGray(false)
			self.m_donationDescTxt:setString(getLang("4249933")) -- 4249933=圣诞幸运儿抽奖资格（已激活）\n激活后可在12月25日幸运儿活动中有机会获奖
			if self.actId == "57346" then
				self.m_donationDescTxt:setString(getLang("500050")) -- 500050=获得资格提示
			end
		end
		self.m_listView:setContentSize(self.m_donationDescTxt:getContentSize())
		self.m_listView:setContentOffset(cc.p(0, self.ui.m_donationDescList:getContentSize().height - self.m_donationDescTxt:getContentSize().height))
		
		local rewardId = data.rewardId
		if rewardId ~= "" then
			self:setReward(rewardId)
		end		
		local lessTime = data.lessTime / 1000
		if lessTime > 0 then
			self.luckyTime = lessTime + 10 --给个延迟10秒的假数据，后台整点开奖，处理得慢。。。
		else
			--最后一期抽奖时间结束后,lessTime服务器给值-1
			self.ui.m_timeLabel:setString(getLang("4249940"))
		end 

		local luckyDogs = data.luckyDogs	




		if not CCCommonUtilsForLua:isFunOpenByKey("countrywar_lucky_dog") and #luckyDogs > 0 then
			-- dump(luckyDogs,"hxq luckyDogs is")
			self.ui.m_castleNode:removeAllChildren()
			self.ui.m_bgNode:removeAllChildren()
			self.ui.m_infoNode:setVisible(false)
			self.ui.m_obtainBtn:setVisible(false)
			self.ui.m_bgSprRight:setVisible(false)
			self.ui.m_bgSprLeft:setVisible(false)
			self.ui.m_LuckyIconNode:setPositionY(160)
			self.ui.m_donationDescNode:setPositionY(255)
			self.ui.m_picLabel:setPositionY(160)
			self.ui.m_sprIconBg:setVisible(true)
			self.ui.m_tblBG:setVisible(true)
			self:setLuckyDogs(luckyDogs)
		end
        --国战幸运儿
		if  CCCommonUtilsForLua:isFunOpenByKey("countrywar_lucky_dog") then 
			self.m_targetScore = data.targetScore
			self.m_myScore = data.myScore

            self.ui.m_lbProgresss:setString(self.m_myScore.."/"..self.m_targetScore)
            local progress =  self.m_myScore/self.m_targetScore > 1 and 1 or self.m_myScore/self.m_targetScore
            self.ui.m_sprCurProgress:setScaleX(progress)

            self.ui.m_btnWinningList:setVisible( #luckyDogs > 0)
            self.ui.m_nodeWinnerLabel:setVisible(true)
          
           if(#luckyDogs > 0) then
           	self:setLuckyDogs(luckyDogs)
           end
         
		end
	end
end

--获取历史名单后的刷新
function FestivalActivitiesLuckyDogsNode:refreshUI()
	local data = self.luckyDogsCtl:getHistoryData(self.actId)
	if self.tableIndex then
		table.remove( data, self.tableIndex )
		self.tableIndex = nil
	end
	self:setLuckyDogs(data)
end

--处理名单数据
function FestivalActivitiesLuckyDogsNode:setLuckyDogs(luckyDogsTbl)
	if self.luckyDogs == nil then
		self.luckyDogs = {}
	end

	if luckyDogsTbl[#luckyDogsTbl].lotteryNum == nil then
		table.remove( luckyDogsTbl, #luckyDogsTbl )
	end

	 dump(luckyDogsTbl,"hxq luckyDogsTbl is")

	if #luckyDogsTbl > 1 then
		table.sort( luckyDogsTbl, function(a,b) 
			return tonumber(a.lotteryNum) > tonumber(b.lotteryNum)
		end
		)

	end
	--第几期名单	
	local function checkIndex()
		local index = 0
		if #luckyDogsTbl > 1 and luckyDogsTbl[#luckyDogsTbl].lotteryNum ~= nil then
			index = tonumber(luckyDogsTbl[#luckyDogsTbl].lotteryNum)
		end
		return index			
	end
	local lotteryNum = checkIndex()

	if lotteryNum ~= 0 then
		--记录当前开奖期数		
		self.lotteryNum = lotteryNum
		self.luckyDogs = luckyDogsTbl
	end
	self:setTblViewData()
end

--处理名单列表
function FestivalActivitiesLuckyDogsNode:setTblViewData( )
	local tblData = self.luckyDogs

	if self.lotteryNum > 1 then
		self.tableIndex = #tblData + 1
		table.insert(tblData,{getMore=true,parent=self})
	end
	self.ui:setTableViewDataSource("m_luckyDogsTbl", tblData)
	if self.offset then
		self.ui.m_luckyDogsTbl:setContentOffset(self.offset)
	-- else
	-- 	self.ui.m_luckyDogsTbl:setContentOffset(ccp(0,-380))
	end
	self.offset = self.ui.m_luckyDogsTbl:getContentOffset()
end

--图标置灰，排版
function FestivalActivitiesLuckyDogsNode:setSprGray(isGray)
	--dump(isGray,"FestivalActivitiesLuckyDogsNode:setSprGray----")
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_LuckyIcon, isGray)
	if isGray then
		self.ui.m_obtainBtn:setVisible(true)
	else
		self.ui.m_obtainBtn:setVisible(false)
		--self.ui.m_bgSprRight:setScaleY(1.2)
		--self.ui.m_bgSprLeft:setScaleY(1.2)
		--self.ui.m_picLabel:setPositionY(160)
		--self.ui.m_LuckyIconNode:setPositionY(160)
	end
end

--奖励预览
function FestivalActivitiesLuckyDogsNode:setReward(rewardId)
	local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
	local rewardData = arrayToLuaTable(reward)
	if #rewardData > 0 then
		self.ui.m_listTableView:setTouchEnabled(true)
		self.ui:setTableViewDataSource("m_listTableView", rewardData)
	else
		self.m_requestedRewardId = rewardId
		GlobalData:call("requestRewardData", rewardId)
	end
end

--刷新倒计时
function FestivalActivitiesLuckyDogsNode:updateTime(dt)
	if self.luckyTime then
		local lessTime = self.luckyTime - getTimeStamp()
		if lessTime >= 0 then
			self.ui.m_timeLabel:setString(getLang("4249935",CC_SECTOA(lessTime)))
		elseif lessTime < 0 and lessTime >= -2 then --2秒，不能再多了
			--刷新数据
			self:reqData()
		end		
	end
end

function FestivalActivitiesLuckyDogsNode:addBtnPaticle()
end

--请求界面数据
function FestivalActivitiesLuckyDogsNode:reqData()
	dump(self.actId,"hxq self.actId is")
	self.luckyDogsCtl:reqData(self.actId)
end

--请求历史名单
function FestivalActivitiesLuckyDogsNode:reqHistoryData()
	--num：上一期
	local num = self.lotteryNum - 1
	if num > 0 then
		self.luckyDogsCtl:reqHistoryData(self.actId,num)
	end
end

--点击说明
function FestivalActivitiesLuckyDogsNode:onClickDesc()
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(self.desLabel))
	PopupViewController:call("addPopupView", view)
end

--点击图标
function FestivalActivitiesLuckyDogsNode:onClickDonationCount()
	self.ui.m_donationDescNode:setVisible(not self.ui.m_donationDescNode:isVisible())
end

--跳转
function FestivalActivitiesLuckyDogsNode:onClickObtain()
	if self.actIdNext and self.actIdNext ~= "" then
		local dict = CCDictionary:create()
		dict:setObject(CCString:create(self.actIdNext), "activityId")
		CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_OPEN_ACTIVIY", dict)
	end
end

function FestivalActivitiesLuckyDogsNode:onClickWinningList()


	local isvisible =  self.ui.m_nodeWiningList:isVisible()
	
	 self.ui.m_nodeWiningList:setVisible(not isvisible)
	 local text = isvisible and "500119"  or "301149"

	 self.ui.m_nodeProgress:setVisible(isvisible)
	 self.ui.m_infoNode:setVisible(isvisible)

	 CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnWinningList, getLang(text))
end

return FestivalActivitiesLuckyDogsNode