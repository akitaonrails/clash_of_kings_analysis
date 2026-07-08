local FLOWER_RWD_UPDATE = "flower.rwd.update"

local PlayerFlowerView = class("PlayerFlowerView",
	function()
		return PopupBaseView:create() 
	end
)
PlayerFlowerView.__index = PlayerFlowerView

-- FlowerRewardState
FlowerRewardState = 
{
    Local = 1, -- 本服
	Global = 2, -- 全服
	Charm = 3, -- 魅力值
}


function PlayerFlowerView:ctor()
	self.lastTime = 0
end

function PlayerFlowerView:create()
	local view = PlayerFlowerView.new()
	if (view:initView()) then
		return view
	end
	return nil
end

function PlayerFlowerView:initView()
	if (self:init(true, 0)) then
		self:setHDPanelFlag(true)
		CCLoadSprite:call("doResourceByCommonIndex", 11, true)
		CCLoadSprite:call("doResourceByCommonIndex", 306, true)
		CCLoadSprite:call("doResourceByCommonIndex", 503, true)
		self.FlowerDataController = Drequire("game.player.FlowerDataController").new()
		self.isFlowerCharmOpen = self.FlowerDataController.isFlowerCharmOpen()
		self.isFlowerAllSev = CCCommonUtilsForLua:isFunOpenByKey("flowers_all_sev") --全服

		local ccbUri = "PlayerFlowerView_lua.ccbi"
		local proxy = cc.CCBProxy:create()
		local node = CCBReaderLoad(ccbUri, proxy, self)

		local function onNodeEvent(event)
			if event == "enter" then
				self:onEnter()
			elseif event == "exit" then
				self:onExit()
			elseif event == "cleanup" then
				self:onCleanup()
 			end
		end
		node:registerScriptHandler(onNodeEvent)
		self:addChild(node)
		
		if CCCommonUtilsForLua:isIosAndroidPad() then self:setScale(2.4) end

		local nodeSize = node:getContentSize()
		self:setContentSize(nodeSize)

		local winSize = getWinSize()
		CCCommonUtilsForLua:call("makeBatchBG", self.m_bgNode, winSize, ccp(0.5, 1), 1)

		local extH = self:call("getExtendHeight")
		local listSize = self.m_infoList:getContentSize()
		local listH = listSize.height + extH
		local listNodeH = 440

		self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY() - extH)
		self.m_infoList:setContentSize(CCSizeMake(listSize.width, listH))
		self.m_infoNode:setPositionY(listH)

		local headImgNode = HFHeadImgNode:call("create")

		local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
		local picVer = playerInfo:getProperty("picVer")
		local pic = playerInfo:getProperty("pic")
		self.m_uid = playerInfo:getProperty("uid")
		
		local cmd = myRequire("game.command.FlowerCanvassCdCommand").create(self.m_uid) 
		cmd:send()

		if (pic ~= "") then
			pic = pic .. ".png"
			local head = CCLoadSprite:call("createSprite", pic, CCLoadSpriteType_HEAD_ICON)
			CCCommonUtilsForLua:setSpriteMaxSize(head, 100)
			self.m_iconNode:addChild(head)

			if (CCCommonUtilsForLua:call("isUseCustomPic", picVer)) then
				local url = CCCommonUtilsForLua:call("getCustomPicUrl", uid, picVer)
				headImgNode:call("initHeadImgUrl2", self.m_iconNode, url, 1.0, 100, true)
			end
		end

		local alName = ""
		if (playerInfo:call("isInAlliance")) then
			local shortName = playerInfo:getProperty("allianceInfo"):getProperty("shortName")
			alName = alName .. "(" .. shortName .. ")"
		end

		local name = playerInfo:getProperty("name")
		self.m_nameLabel:setString(alName .. name)

		local flowerNum = playerInfo:getProperty("flowerNum")
		self.m_flowerLabel:setString(getLang("164242", flowerNum))

		local x = self.m_flowerLabel:getPositionX() + self.m_flowerLabel:getContentSize().width * self.m_flowerLabel:getScaleX() + 50
		self.m_flowerIcon:setPositionX(x)

		CCCommonUtilsForLua:setButtonTitle(self.m_recordBtn, getLang("164248"))
		CCCommonUtilsForLua:setButtonTitle(self.m_rankBtn,getLang("113862"))
		CCCommonUtilsForLua:setButtonTitle(self.m_lobbingBtn,getLang("9450289"))
		self.m_info1Label:setString(getLang("170008"))
		self.m_info2Label:setString(getLang("164245"))
		self.m_nLabel:setString("N")
		self.m_itemDesNode:setVisible(false)

		local NewFlowerMsg = GeneralManager:call("getInstance"):getProperty("NewFlowerMsg")
		if (NewFlowerMsg) then
			self.m_nNode:setVisible(true)
		else
			self.m_nNode:setVisible(false)
		end

		--152060;Nameplate_rose|152073;Nameplate_qiubite 奖励名牌
		self.m_rewardWorldLocal = {}
		self.m_rewardWorldGlobal = {}
		local rewardWordTbl = string.split(GeneralManager:call("getInstance"):getProperty("m_rewardWordBg") , "|")
		for k,v in pairs(rewardWordTbl) do
			if k == 1 then
				self.m_rewardWorldLocal = string.split(v , ";")
			elseif k == 2 then
				self.m_rewardWorldGlobal = string.split(v , ";")
			end
		end

		self.m_touchNodes = {}
		self.m_itemIdVec = {}

		self.touchLayer = cc.Layer:create()
		self:addChild(self.touchLayer)

		CCCommonUtilsForLua:setButtonTitle(self.m_rankBtn1, getLang("140460"))
		CCCommonUtilsForLua:setButtonTitle(self.m_rankBtn2, getLang("140459"))

		CCCommonUtilsForLua:setButtonTitle(self.m_charmBtn, getLang("9200271"))
		CCCommonUtilsForLua:setButtonTitle(self.m_btnSendFlowers, getLang("9200280"))
		self.m_labelCurCharm:setString(getLang("9200276"))
		self.m_labelPreCharm:setString(getLang("9200273",0))
		self.m_labelPreCharmEff:setString(getLang("9200274")..getLang("110077"))
		self.m_labelCharmEff:setString(getLang("9200274"))
		self.m_labelCurTip:setString(getLang("9200285"))
		self.m_labelNextCharmEff:setString(getLang("9200277"))
		self.m_preEff1Node:setVisible(false)
		self.m_preEff2Node:setVisible(false)

		--默认
		self.isCurStateSet = false
		self.m_nowRewardState = FlowerRewardState.Local
		if self.isFlowerCharmOpen then 
			self.m_nowRewardState = FlowerRewardState.Charm
		elseif self.isFlowerAllSev then 
			self.m_nowRewardState = FlowerRewardState.Global
		end

		local function touchHandle( eventType, x, y )
			if eventType == "began" then
				return self:onTouchBegan(x, y)
			elseif eventType == "moved" then
			
			else
				self:onTouchEnded(x, y)
			end
		end
		self.touchLayer:registerScriptTouchHandler(touchHandle)
		self.touchLayer:setTouchEnabled(true)
		self.touchLayer:setSwallowsTouches(false)

		return true
	end

	return false
end

function PlayerFlowerView:showCharmInfo( bShow )
	self.m_charmInfoNode:setVisible(bShow==true)
	self.m_nameLabel:setVisible(bShow~=true)
	self.m_flowerLabel:setVisible(bShow~=true)

	self.m_charmMainNode:setVisible(bShow==true)
	self.m_labelTime:setVisible(bShow==true)
	self.m_sprBg1:setVisible(bShow~=true)
	self.m_sprBg2:setVisible(bShow~=true)
	self.m_rwd1Node:setVisible(bShow~=true)
	self.m_rwd2Node:setVisible(bShow~=true)
	self.m_rwd3Node:setVisible(bShow~=true)
	self.m_curRankLabel:setVisible(bShow~=true)
	self.m_lastRankLabel:setVisible(bShow~=true)
	self.m_lRankLabel:setVisible(bShow~=true)
	self.m_cRankLabel:setVisible(bShow~=true)

	local infoStr = getLang("164245") 	--164245=鲜花排名奖励：
	if bShow then 
		infoStr = getLang("9200271") 	--9200271=魅力值
	end
	self.m_info2Label:setString(infoStr)
end

function PlayerFlowerView:initCdTime(ref)
	MyPrint("PlayerFlowerView:initCdTime", ref)
	if ref == nil then 
		return
	end
	local srcCdTime = ref:valueForKey("srcCdTime"):doubleValue()
	local targetCdTime = ref:valueForKey("targetCdTime"):doubleValue()
	MyPrint("srcCdTime targetCdTime ", srcCdTime, targetCdTime)

	self.lastTime = math.max(srcCdTime, targetCdTime) 

	self:onEnterFrame(0)

end
function PlayerFlowerView:onEnter()
	self:setTitleName(getLang("164241"))
	self:onEnterFrame(0)
	if self.isFlowerAllSev and (not self.isFlowerCharmOpen) then -- 全服+本服
		self.node_changePage:setVisible(true)
		self.m_info1Label:setVisible(false)
		self.img_TitleBg:setVisible(false)
		self.img_rewardWordBg:setVisible(false)
		local function callback1(pObj) self:retGlobalData(pObj) end
		local handler1 = self:registerHandler(callback1)
		CCSafeNotificationCenter:registerScriptObserver(self, handler1, FLOWER_RWD_UPDATE)
	elseif (not self.isFlowerAllSev) and (not self.isFlowerCharmOpen) then --本服
		self.node_changePage:setVisible(false)
		self.m_info1Label:setVisible(true)
		self.img_TitleBg:setVisible(true)
		self.img_rewardWordBg:setVisible(true)
		local function callback1(pObj) self:retData(pObj) end
		local handler1 = self:registerHandler(callback1)
		CCSafeNotificationCenter:registerScriptObserver(self, handler1, FLOWER_RWD_UPDATE)
	elseif (not self.isFlowerAllSev) and self.isFlowerCharmOpen then --魅力+本服
		self.node_changePage:setVisible(true)
		self.m_charmBtn:setVisible(true)
		self.m_charmBtn:setAnchorPoint(0,0.5)
		self.m_charmBtn:setPositionX(0)
		self.m_rankBtn1:setAnchorPoint(0,0.5)
		self.m_rankBtn1:setPositionX(310)
		self.m_rankBtn2:setVisible(false)
		self.m_info1Label:setVisible(false)
		self.img_TitleBg:setVisible(false)
		self.img_rewardWordBg:setVisible(false)
		registerScriptObserver(self, self.onCharmDataBack, self.FlowerDataController.msgCharmDataBack)
		self.FlowerDataController:pullCharmData()
	elseif self.isFlowerAllSev and self.isFlowerCharmOpen then --魅力+本服+全服
		self.node_changePage:setVisible(true)
		self.m_charmBtn:setVisible(true)
		self.m_info1Label:setVisible(false)
		self.img_TitleBg:setVisible(false)
		self.img_rewardWordBg:setVisible(false)
		self.m_charmBtn:setAnchorPoint(0,0.5)
		self.m_charmBtn:setPositionX(10)
		self.m_charmBtn:setPreferredSize(cc.size(205, 75))
		self.m_rankBtn1:setAnchorPoint(0,0.5)
		self.m_rankBtn1:setPositionX(215)
		self.m_rankBtn1:setPreferredSize(cc.size(205, 75))
		self.m_sprFlowerLocal:setAnchorPoint(1,1)
		self.m_sprFlowerLocal:setPositionX(205)
		self.m_rankBtn2:setAnchorPoint(0,0.5)
		self.m_rankBtn2:setPositionX(420)
		self.m_rankBtn2:setPreferredSize(cc.size(205, 75))
		self.m_sprFlowerAll:setAnchorPoint(1,1)
		self.m_sprFlowerAll:setPositionX(205)
		self:showCharmInfo(true)
		registerScriptObserver(self, self.onCharmDataBack, self.FlowerDataController.msgCharmDataBack)
		self.FlowerDataController:pullCharmData()
	end
	-- 获取鲜花奖励信息，在GeneralManager请求C++
	GeneralManager:call("getInstance"):call("startGetFlowerRank")

	local function callback(pObj) self:initCdTime(pObj) end
	local handler = self:registerHandler(callback)
	CCSafeNotificationCenter:registerScriptObserver(self,handler, "GET_FLOWER_CANVASS_CD_COMMAND")


	local function callback2(pObj) 
		local arr = CCArray:create()
		arr:addObject(CCString:create(self.m_uid))
		local playerInfo = GlobalData:call("getPlayerInfo")
		-- //  9450292=大家快来给{0}送鲜花吧！
		CCCommonUtilsForLua:call("shareInKindom", "9450292|" .. playerInfo:getProperty("name"), arr)
		if playerInfo:call("isInAlliance") then
			CCCommonUtilsForLua:call("shareInAlliance", "9450292|" .. playerInfo:getProperty("name"), arr)
		end
		self:initCdTime(pObj) 
	end
	local handler2 = self:registerHandler(callback2)
	CCSafeNotificationCenter:registerScriptObserver(self, handler2,"GET_FLOWER_CANVASS_COMMAND")

	local function updatefunc(dt) self:onEnterFrame(dt) end 
	self.entry = tonumber(self:getScheduler():scheduleScriptFunc(updatefunc,1.0,false))

	if not self.isCurStateSet then 
		self.isCurStateSet = true
		self:changePages(self.m_nowRewardState)
	end
end

function PlayerFlowerView:onCharmDataBack()
	dump("PlayerFlowerView:onCharmDataBack")
	self.charmTblData = nil
	self.charmTimeLeft = nil 
	local charmTblData = self.FlowerDataController.charmTblData
	if not charmTblData then 
		return
	end

	self.charmTblData = charmTblData
	self.charmTimeLeft = tonumber(self.charmTblData.residualTime)
	local INVALID_DATA = 911911911
	local MAX_LV = self.FlowerDataController:getMaxLv()
	local function getMaxCharmValueByLv( lv )
		if not lv then 
			return INVALID_DATA
		end
		local maxCharmValue = INVALID_DATA
		local xmlData = CCCommonUtilsForLua:getGroupByKey("flower_charm")
		if xmlData then
			for k,v in pairs(xmlData) do
				if atoi(v.charm_lv) == atoi(MAX_LV) then
					maxCharmValue = tonumber(CCCommonUtilsForLua:getPropById(tostring(k), "charm_value"))
				end
				if atoi(v.charm_lv) == lv then
					local charmValue = tonumber(CCCommonUtilsForLua:getPropById(tostring(k), "charm_value"))
					return charmValue
				end
			end
		end
		return maxCharmValue
	end

	local function getEffByLv( lv )
		local effTable = {}
		if not lv then 
			return effTable
		end
		local xmlData = CCCommonUtilsForLua:getGroupByKey("flower_charm")
		if xmlData then
			for k,v in pairs(xmlData) do
				if v.charm_lv == lv then
					local skill1 = CCCommonUtilsForLua:getPropById(tostring(k), "skill1")
					local skill2 = CCCommonUtilsForLua:getPropById(tostring(k), "skill2")
					local skill3 = CCCommonUtilsForLua:getPropById(tostring(k), "skill3")
					if skill1 then --"155072;1"
						local tbl = string.split(skill1,";")
						-- dump(tbl,"string.split(skill1)+++")
						if tbl and #tbl >=2 then 
							skill1 = getLang(tbl[1],tbl[2])
							table.insert(effTable, #effTable+1, skill1)
							-- dump(skill1,"skill1+++")
						else
							skill1 = nil
						end
					end
					if skill2 then 
						local tbl = string.split(skill2,";")
						if tbl and #tbl >=2 then 
							skill2 = getLang(tbl[1],tbl[2])
							table.insert(effTable, #effTable+1, skill2)
						else
							skill2 = nil
						end
					end
					if skill3 then --"155072;1|155072;1"
						local tbl = string.split(skill3,"|")
						for k,v in ipairs(tbl) do
							local effTbl = string.split(v,";")
							if effTbl and #effTbl >=2 then 
								local effStr = getLang(effTbl[1],effTbl[2])
								table.insert(effTable, #effTable+1, effStr)
							end
						end
					end
				end
			end
		end
		return effTable
	end  
	local curLv = tonumber(charmTblData.charmLv)
	local nextLvMaxCharmValue = getMaxCharmValueByLv(curLv+1)
	local pro = tonumber(charmTblData.charmValue)/nextLvMaxCharmValue
	
	--上期加成
	self.m_labelPreCharm:setString(getLang("9200273",tonumber(charmTblData.lastCharmValue)))
	local effPreTable = getEffByLv(charmTblData.lastCharmLv)
	if #effPreTable > 0 then
		self.m_layerPreEff:setVisible(true)
		self:addBuffContent(self.m_layerPreEff, effPreTable, 2, cc.c3b(0, 255, 0), 18)
		self.m_labelPreCharmEff:setString(getLang("9200274"))
	else
		self.m_layerPreEff:setVisible(false)
		self.m_labelPreCharmEff:setString(getLang("9200274")..getLang("110077")) --魅力加成：无
	end

	--本期加成
	local proStr = charmTblData.charmValue.."/"..nextLvMaxCharmValue
	self.m_labelCurCharmLv:setString(getLang("155052", tonumber(charmTblData.charmLv))) 
	self.m_labelPro:setString(proStr)
	self.m_labelEff1:setString("")
	self.m_labelEff2:setString("")
	if tonumber(charmTblData.charmValue) == 0 then 
		self.m_proLeft:setVisible(false)
		self.m_proMain:setVisible(false)
		self.m_proRight:setVisible(false)
	elseif tonumber(charmTblData.charmValue) < nextLvMaxCharmValue then  
		self.m_proLeft:setVisible(true)
		self.m_proMain:setVisible(true)
		self.m_proRight:setVisible(false)
		self.m_proMain:setPreferredSize(cc.size(360*pro, 24))
	elseif tonumber(charmTblData.charmValue) >= nextLvMaxCharmValue then
		self.m_proLeft:setVisible(true)
		self.m_proMain:setVisible(true)
		self.m_proRight:setVisible(true)
		self.m_proMain:setPreferredSize(cc.size(360, 24))
	end
	local effTable = getEffByLv(charmTblData.charmLv)
	if #effTable == 0 then
		self:addBuffContent(self.m_layerEff, effTable, 0, cc.c3b(255, 206, 87), 18)
	else
		self:addBuffContent(self.m_layerEff, effTable, 2, cc.c3b(255, 206, 87), 18)
	end

	--下期加成
	self.m_labelNextEff1:setString("")
	self.m_labelNextEff2:setString("")
	self.m_labelNextTip:setString(getLang("9200286", nextLvMaxCharmValue))
	if charmTblData.charmLv == MAX_LV then 
		self.m_labelNextEff1:setString(getLang("9200283")) --9200283=当前加成已达最大值
		self.m_labelNextEff1:setVisible(true)
		self.m_labelNextEff2:setVisible(false)
		self.m_labelNextTip:setVisible(false)
	else
		local nextEffTable = getEffByLv(tostring(tonumber(charmTblData.charmLv)+1))
		if #nextEffTable == 0 then
			self:addBuffContent(self.m_layerNextEff, nextEffTable, 1, cc.c3b(255, 206, 87), 18)
		else
			self:addBuffContent(self.m_layerNextEff, nextEffTable, 2, cc.c3b(255, 206, 87), 18)
		end
	end
end

function PlayerFlowerView:addBuffContent(layer, buffArr, tag, color, fontSize)
	layer:removeAllChildren()
	local scrollView = cc.ScrollView:create()
    local viewSize = layer:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    layer:addChild(scrollView)

	local str = ""
	if tag == 0 then -- 无
		str = getLang("110077")
	elseif tag == 1 then -- 当前加成已达最大值
		str = getLang("9200283")
	else
		for k,v in ipairs (buffArr) do
			local extStr = ""
			if k ~= #buffArr then
				extStr = "\n"
			end
			str = str .. v .. extStr
		end
	end

    local buffContent = cc.Label:createWithSystemFont(str, "Helvetica", fontSize, cc.size(viewSize.width,0))
    buffContent:setColor(color)
    scrollView:addChild(buffContent)
    scrollView:setContentSize(buffContent:getContentSize())
    scrollView:setContentOffset(cc.p(0, viewSize.height - buffContent:getContentSize().height))
end

function PlayerFlowerView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, FLOWER_RWD_UPDATE)
	CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_FLOWER_CANVASS_CD_COMMAND")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "GET_FLOWER_CANVASS_COMMAND")

	self:getScheduler():unscheduleScriptEntry(self.entry)
	-- self:getScheduler():unscheduleScriptEntry(self.entry1)
    unregisterScriptObserver(self, self.FlowerDataController.msgCharmDataBack)
end

function PlayerFlowerView:onCleanup()
	-- body
end

function PlayerFlowerView:retData(param)
	self.node_rewardWordBg:removeAllChildren()
	if CCCommonUtilsForLua:isFunOpenByKey("flowers_all_sev") then
		self.m_info3Label:setString(getLang(self.m_rewardWorldLocal[1]))
		self.img_rewardWordBg:setVisible(false)
		self.node_rewardWordBg:setVisible(true)
		local worldSpr = CCLoadSprite:createSprite(self.m_rewardWorldLocal[2] .. ".png")
		self.node_rewardWordBg:addChild(worldSpr)
	else
		self.m_info3Label:setString(getLang("164247"))
		self.img_rewardWordBg:setVisible(true)
		self.node_rewardWordBg:setVisible(false)
	end
	self:changePages(FlowerRewardState.Local)
	self.m_curRankLabel:setString(getLang("164243", ""))
	self.m_lastRankLabel:setString(getLang("164244", ""))
	local curFlowerRank = GeneralManager:call("getInstance"):getProperty("m_curFlowerRank")
	self.m_cRankLabel:setString(tostring(curFlowerRank))
	if (curFlowerRank > 5000) then self.m_cRankLabel:setString("5000+") end

	local lastFlowerRank = GeneralManager:call("getInstance"):getProperty("m_lastFlowerRank")
	self.m_lRankLabel:setString(tostring(lastFlowerRank))
	if (lastFlowerRank > 5000) then self.m_lRankLabel:setString("5000+") end

	local curRequestFlower = GeneralManager:call("getInstance"):getProperty("m_curRequestFlower")
	local maxRequestFlower = GeneralManager:call("getInstance"):getProperty("m_maxRequestFlower")
	local tmpStr = curRequestFlower .. "/" .. maxRequestFlower
	self.m_info4Label:setString(getLang("164303", tmpStr))

	if (maxRequestFlower == 0) then self.m_info4Label:setString("") end

	local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

	local rewardIdVec = GeneralManager:call("getInstance"):getProperty("m_rewardIdVec")
	local count = #rewardIdVec
	for i = 1, count, 1 do
		if (i == 4) then break end

		local rwdId = rewardIdVec[i]
		local rankRwdMap = ActivityController:call("getInstance"):getProperty("m_RankRwdMap")
		dump(rankRwdMap, "rankRwdMap")

		local rewardArr
		if rankRwdMap[rwdId] then rewardArr = rankRwdMap[rwdId] end

		local parentNode
		if (i == 1) then
			parentNode = self.m_rwd1Node
		elseif (i == 2) then
			parentNode = self.m_rwd2Node
		elseif (i == 3) then
			parentNode = self.m_rwd3Node
		end

		if (rewardArr and parentNode) then
			local offx = 100
			local num = 0
			self.m_itemIdVec = {}
			for j = 0, rewardArr:count() - 1, 1 do
				if (num >= 4) then break end
				local dict = tolua.cast(rewardArr:objectAtIndex(j), "CCDictionary")
				local _type = dict:valueForKey("type"):intValue()
				if (_type == RewardTypeConfig.R_GOODS or _type == RewardTypeConfig.R_EQUIP) then
					local valueDict = dict:objectForKey("value")
					local itemId = valueDict:valueForKey("id"):intValue()
					local rewardAdd = valueDict:valueForKey("num"):intValue()
					local nameStr = RewardController:call("getInstance"):call("getNameByType", _type, itemId)
					local node = cc.Node:create()
					node:setPosition(ccp(j * 120 + offx, 0))
					parentNode:addChild(node)

					local iconBg = CCLoadSprite:call("createSprite", "icon_kuang.png")
					CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 90, true)
					node:addChild(iconBg)

					if (_type == RewardTypeConfig.R_GOODS) then
						-- CCCommonUtilsForLua:createGoodsIcon(itemId, node, CCSizeMake(80, 80))
						local iconNode = cc.Node:create()
						node:addChild(iconNode)
						local itemData = {
					        type = 0,
					        itemId = tostring(itemId),
					        num = 1
					    }

					    LibaoCommonFunc.createDataItemTouchNode({
					                itemData = itemData,
					                iconNode = iconNode,
					                iconSize = 80,
					                numLabel = nil,
					                -- beTouch = true,   默认可以触摸
					                touchParentNode = self.m_infoList,
					                })
					else
						ActivityController:call("getInstance"):call("createEquipIcon", node, tostring(itemId), 80)
					end

					local labelbg = CCLoadSprite:call("createSprite", "frame_03.png")
					labelbg:setScale(0.5, 0.8)
					labelbg:setFlipX(true)
					labelbg:setPosition(ccp(0, -30))
					node:addChild(labelbg)

					local label = CCLabelIF:call("create2", tostring(rewardAdd), 24)
					label:call("setHorizontalAlignment", 2)
					tolua.cast(label, "cc.Node"):setPosition(ccp(33, -30))
					node:addChild(tolua.cast(label, "cc.Node"))

					self.m_touchNodes[#self.m_touchNodes + 1] = node
					-- self.m_itemIdVec[#self.m_itemIdVec + 1] = itemId

					num = num + 1
				else
					local rewardAdd = dict:valueForKey("value"):intValue()
					local nameStr = RewardController:call("getInstance"):call("getNameByType", _type, 0)
					local node = cc.Node:create()
					node:setPosition(ccp(j * 120 + offx, 0))
					parentNode:addChild(node)

					local iconBg = CCLoadSprite:call("createSprite", nameStr)
					CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 90, true)
					node:addChild(iconBg)

					num = num + 1
				end
			end
		end
	end
end

function PlayerFlowerView:retGlobalData(param)
	self:changePages(FlowerRewardState.Global)
	self.m_curRankLabel:setString(getLang("164243", ""))
	local curGlobalFlowerRank = GeneralManager:call("getInstance"):getProperty("m_curGlobalFlowerRank")
	self.m_cRankLabel:setString(tostring(curGlobalFlowerRank))
	if (curGlobalFlowerRank > 5000) then self.m_cRankLabel:setString("5000+") end

	self.m_lRankLabel:setString("")
	self.m_lastRankLabel:setString("")
	self.node_rewardWordBg:removeAllChildren()
	self.m_info3Label:setString(getLang(self.m_rewardWorldGlobal[1]))
	local worldSpr = CCLoadSprite:createSprite(self.m_rewardWorldGlobal[2] .. ".png")
	self.node_rewardWordBg:addChild(worldSpr)
	local curRequestFlower = GeneralManager:call("getInstance"):getProperty("m_curRequestFlower")
	local maxRequestFlower = GeneralManager:call("getInstance"):getProperty("m_maxRequestFlower")
	local tmpStr = curRequestFlower .. "/" .. maxRequestFlower
	self.m_info4Label:setString(getLang("164303", tmpStr))

	if (maxRequestFlower == 0) then self.m_info4Label:setString("") end

	local rewardIdVec = GeneralManager:call("getInstance"):getProperty("m_rewardIdGlobalVec")
	local count = #rewardIdVec
	local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
	for i = 1, count, 1 do
		if (i == 4) then break end

		local rwdId = rewardIdVec[i]
		local rankRwdMap = ActivityController:call("getInstance"):getProperty("m_RankRwdMap")
		-- dump(rankRwdMap, "rankRwdMap")

		local rewardArr
		if rankRwdMap[rwdId] then rewardArr = rankRwdMap[rwdId] end

		local parentNode
		if (i == 1) then
			parentNode = self.m_rwd1Node
		elseif (i == 2) then
			parentNode = self.m_rwd2Node
		elseif (i == 3) then
			parentNode = self.m_rwd3Node
		end

		if (rewardArr and parentNode) then
			local offx = 100
			local num = 0
			self.m_itemIdVec = {}
			for j = 0, rewardArr:count() - 1, 1 do
				if (num >= 4) then break end
				local dict = tolua.cast(rewardArr:objectAtIndex(j), "CCDictionary")
				local _type = dict:valueForKey("type"):intValue()
				if (_type == RewardTypeConfig.R_GOODS or _type == RewardTypeConfig.R_EQUIP) then
					local valueDict = dict:objectForKey("value")
					local itemId = valueDict:valueForKey("id"):intValue()
					local rewardAdd = valueDict:valueForKey("num"):intValue()
					local nameStr = RewardController:call("getInstance"):call("getNameByType", _type, itemId)
					local node = cc.Node:create()
					node:setPosition(ccp(j * 120 + offx, 0))
					parentNode:addChild(node)

					local iconBg = CCLoadSprite:call("createSprite", "icon_kuang.png")
					CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 90, true)
					node:addChild(iconBg)

					if (_type == RewardTypeConfig.R_GOODS) then
						-- CCCommonUtilsForLua:createGoodsIcon(itemId, node, CCSizeMake(80, 80))
						local iconNode = cc.Node:create()
						node:addChild(iconNode)
						local itemData = {
					        type = 0,
					        itemId = tostring(itemId),
					        num = 1
					    }

					    LibaoCommonFunc.createDataItemTouchNode({
					                itemData = itemData,
					                iconNode = iconNode,
					                iconSize = 80,
					                -- numLabel = nil,
					                -- beTouch = true,   默认可以触摸
					                touchParentNode = self.m_infoList,
					                })
					else
						ActivityController:call("getInstance"):call("createEquipIcon", node, tostring(itemId), 80)
					end

					local labelbg = CCLoadSprite:call("createSprite", "frame_03.png")
					labelbg:setScale(0.5, 0.8)
					labelbg:setFlipX(true)
					labelbg:setPosition(ccp(0, -30))
					node:addChild(labelbg)

					local label = CCLabelIF:call("create2", tostring(rewardAdd), 24)
					label:call("setHorizontalAlignment", 2)
					tolua.cast(label, "cc.Node"):setPosition(ccp(33, -30))
					node:addChild(tolua.cast(label, "cc.Node"))

					self.m_touchNodes[#self.m_touchNodes + 1] = node
					-- self.m_itemIdVec[#self.m_itemIdVec + 1] = itemId

					num = num + 1
				else
					local rewardAdd = dict:valueForKey("value"):intValue()
					local nameStr = RewardController:call("getInstance"):call("getNameByType", _type, 0)
					local node = cc.Node:create()
					node:setPosition(ccp(j * 120 + offx, 0))
					parentNode:addChild(node)

					local iconBg = CCLoadSprite:call("createSprite", nameStr)
					CCCommonUtilsForLua:setSpriteMaxSize(iconBg, 90, true)
					node:addChild(iconBg)

					num = num + 1
				end
			end
		end
	end
	dump(self.m_itemIdVec, "self.m_itemIdVec is:")
end

function PlayerFlowerView:onTouchBegan(x, y)
	return false
end

function PlayerFlowerView:onTouchEnded(x, y)
	-- local idx = -1
	-- for i = 1, #self.m_touchNodes, 1 do
	-- 	if (isTouchInside(self.m_touchNodes[i], x, y)) then
	-- 		idx = i
	-- 		break
	-- 	end
	-- end

	-- if (idx >= 0) then
	-- 	if (idx <= #self.m_itemIdVec) then

	-- 		local toolId = self.m_itemIdVec[idx]
	-- 		dump(toolId, "toolId is: ")
	-- 		local tool = ToolController:call("getInstance"):call("getToolInfoByIdForLua", toolId)
	-- 		if (tool:call("getName") ~= "") then
	-- 			self.m_itemDesNode:setVisible(true)
	-- 			self.m_itemNameTxt:setString(tool:call("getName"))
	-- 			self.m_itemDesTxt:setString(getLang(tool:getProperty("des")))

	-- 			local wPt = self.m_touchNodes[idx]:getParent():convertToWorldSpace(ccp(self.m_touchNodes[idx]:getPosition()))
	-- 			local nodePt1 = self.m_itemDesNode:getParent():convertToNodeSpace(wPt)
	-- 			self.m_itemDesNode:setPositionY(nodePt1.y)
	-- 			local nodePt2 = self.m_arrowSprDes:getParent():convertToNodeSpace(wPt)
	-- 			self.m_arrowSprDes:setPosition(nodePt2)
	-- 		end
	-- 	end
	-- else
	-- 	self.m_itemDesNode:setVisible(false)
	-- end
end

function PlayerFlowerView:onRecordBtnClick(pSender, pCCControlEvent)
	self.m_nNode:setVisible(false)
	GeneralManager:call("getInstance"):setProperty("NewFlowerMsg", false)

	local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	local recordView = Drequire("game.player.FlowerRecordView"):create(uid)
	PopupViewController:addPopupView(recordView)
end
--排行榜
function PlayerFlowerView:onRankBtnClick(pSender,pCCControlEvent)--wangyian
	self.m_nNode:setVisible(false)
	GeneralManager:call("getInstance"):setProperty("NewFlowerMsg",false)
	local flowerRankView = require("game.rank.PlayerRankListView"):create(7)
	PopupViewController:addPopupInView(flowerRankView)
end
--拉票
function PlayerFlowerView:onLobbingBtnClick(pSender,pCCControlEvent)
	MyPrint("PlayerFlowerView:onLobbingBtnClick ")
	if CCCommonUtilsForLua:isFunOpenByKey("flower_vote") then 	
		local cmd = require("game.command.FlowerCanvassCommand").create(self.m_uid)
		cmd:send()
		
	else 
		LuaController:flyHint("", "", getLang("164560"))
	end
end

function PlayerFlowerView:onEnterFrame(dt)
	MyPrint("PlayerFlowerView:onEnterFrame")
	local now = GlobalData:call("getTimeStamp")
	MyPrint("lasttime",self.lastTime)
	self.cdTime = (self.lastTime/1000) - now

	MyPrint("self.cdTime >> ", self.cdTime)
	if self.cdTime > 0 then
		CCCommonUtilsForLua:setButtonTitle(self.m_lobbingBtn,format_time(self.cdTime))--显示倒计时
		self.m_lobbingBtn:setEnabled(false)
	else
		CCCommonUtilsForLua:setButtonTitle(self.m_lobbingBtn, getLang("9450289"))--显示"拉票"
		self.m_lobbingBtn:setEnabled(true)
	end

	--本期魅力加成倒计时
	if self.isFlowerCharmOpen and self.charmTimeLeft and self.charmTimeLeft > 1000 then
		local timeStr = format_time(self.charmTimeLeft/1000)
		self.m_labelTime:setString(getLang("9200275")..timeStr)
		self.charmTimeLeft = self.charmTimeLeft - 1000
		self.isCharmTimeTick = true
	else
		if self.isCharmTimeTick then 
			self.isCharmTimeTick = false
			local function updateCharmInfo( dt )
				dump("updateCharmInfo+++")
				self.FlowerDataController:pullCharmData()	
				self:getScheduler():unscheduleScriptEntry(self.timerId)
			end
    		math.randomseed(tostring(os.time()):reverse():sub(1, 6))
			local randomNum = math.random(1, 10)
			dump(randomNum,"randomNum+++")
			self.timerId = tonumber(self:getScheduler():scheduleScriptFunc(updateCharmInfo,randomNum,false))
		end
		self.m_labelTime:setString(getLang("9200275").."00:00:00")
	end
end

function PlayerFlowerView:onHelpBtnClick(pSender, pCCControlEvent)
	FaqHelper:call("getInstance"):call("showSingleFAQ", "45238")
end

--本服
function PlayerFlowerView:onClickRankBtn1(pSender, pCCControlEvent)
	self:changePages(FlowerRewardState.Local)
    self:retData(nil)
end

--全服
function PlayerFlowerView:onClickRankBtn2(pSender, pCCControlEvent)
	self:changePages(FlowerRewardState.Global)
    self:retGlobalData(nil)
end

--魅力值
function PlayerFlowerView:onClickCharmBtn(pSender, pCCControlEvent)
	self:changePages(FlowerRewardState.Charm)
end

function PlayerFlowerView:onBtnQuestionClick(pSender, pCCControlEvent)
	CCCommonUtilsForLua:call("flyText", getLang("9200284"))
end

function PlayerFlowerView:onBtnSendFlowerClick(pSender, pCCControlEvent)
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	local myAllianceId = playerInfo:call("getAllianceId")
	dump(myAllianceId, "myAllianceId+++")
	if myAllianceId == "" then
		LuaController:flyHint("", "", getLang("9200278"))
	else
    	CCCommonUtilsForLua.jumpToTarget("112", myAllianceId)
	end
end

function PlayerFlowerView:changePages( pageIndex )
	-- self.m_rwd1Node:removeAllChildren()
	-- self.m_rwd2Node:removeAllChildren()
	-- self.m_rwd3Node:removeAllChildren()
	for i, node in pairs(self.m_touchNodes) do
		node:removeFromParent()
	end
	local function changeBtnFlowerStatus( localStatus, allStatus )
		CCCommonUtilsForLua:setSpriteGray(self.m_sprFlowerLocal, localStatus)
		CCCommonUtilsForLua:setSpriteGray(self.m_sprFlowerAll, allStatus)
	end
	self.m_touchNodes = {}
    if pageIndex == FlowerRewardState.Local then -- 本地
        self.m_rankBtn1:setEnabled(false)
        self.m_rankBtn2:setEnabled(true)
    	self.m_charmBtn:setEnabled(true)
    	self.m_lobbingBtn:setVisible(true)
    	self.m_rankBtn:setVisible(true)
    	self.m_recordBtn:setVisible(true)
		self:showCharmInfo(false)
		changeBtnFlowerStatus(false,true)
    elseif pageIndex == FlowerRewardState.Global then -- 全服
        self.m_rankBtn1:setEnabled(true)
        self.m_rankBtn2:setEnabled(false)
    	self.m_charmBtn:setEnabled(true)
    	self.m_lobbingBtn:setVisible(true)
    	self.m_rankBtn:setVisible(true)
    	self.m_recordBtn:setVisible(true)
		self:showCharmInfo(false)
		changeBtnFlowerStatus(true,false)
    elseif pageIndex == FlowerRewardState.Charm then -- 魅力值
    	self.m_rankBtn1:setEnabled(true)
    	self.m_rankBtn2:setEnabled(true)
    	self.m_charmBtn:setEnabled(false)
    	self.m_lobbingBtn:setVisible(false)
    	self.m_rankBtn:setVisible(false)
    	self.m_recordBtn:setVisible(true)
		self:showCharmInfo(true)
		changeBtnFlowerStatus(true,true)
    end
    self.curPageIndex = pageIndex
end

return PlayerFlowerView