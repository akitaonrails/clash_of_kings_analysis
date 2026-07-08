local RepayViewEx = class("RepayView",PopupBaseView,utils.getExtendClass("adaptXSBottomClass"))
RepayViewEx.__index = RepayViewEx
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
local cellBgWidth = 450
local cellBgHeight = 40

--处理红包、特效等数据
local function ProcessImportantData(itemData)
	-- dump(itemData, "ProcessImportantData+++")
	local hasHongBao = false
	local rowNums = {}
	local fromRow = -1
	local toRow = -1
	if itemData ~= nil then 
		local imp = itemData.important --1;2-3|2
		if imp ~= nil and imp ~= "" then 
			local impTbl = string.split(imp, '|')
			for k,v in pairs(impTbl) do 
				if v ~= nil and v ~= "" then 
					impItem = string.split(v, ';')--1;2-3
					if #impItem >= 1 then 
						if impItem[1] == "1" then --特效数据
							rowNums = string.split(impItem[2],'-')
							if #rowNums == 1 then 
								fromRow = tonumber(rowNums[1])
								toRow = fromRow
							elseif #rowNums == 2 then
								fromRow = tonumber(rowNums[1])
								toRow = tonumber(rowNums[2])
							end
						elseif impItem[1] == "2" then --红包数据
							hasHongBao = true
						end
					end
				end
			end
		end
	end
	return hasHongBao, rowNums, fromRow, toRow
end

-------------------------------------------- RepayViewScoreCell Start --------------------------------------------
local RepayViewScoreCell = class("RepayViewScoreCell", function()
    return CCTableViewCell:new()
end)
local RepayViewScoreCellSize = CCSize(100, 170)
function RepayViewScoreCell:create(param)
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""

	ccbiURL = "ccbi/Lua_RepayPointCellEx.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		print("ActivityBankView loadccb error")
		return false
	end
	self:setContentSize(RepayViewScoreCellSize)
	self:addChild(nodeccb)
    self:refresh(param)
    return self
end

function RepayViewScoreCell:addParticle( bAdd )
	self.m_boxParNode:removeAllChildren()
	if not bAdd then 
		return 
	end
	local prefix = "Feedback_"
	local count = 4
	for i = 2, count do
		local particle = ParticleController:call("createParticle", prefix .. i)
		particle:setPositionType(1)
		particle:setContentSize(cc.size(1000, 1000))
		self.m_boxParNode:addChild(particle)
	end
	local particle2 = ParticleController:call("createParticle", "Feedback_1")
	particle2:setContentSize(cc.size(1000, 1000))
	particle2:setPositionType(1)
	self.m_boxParNode:addChild(particle2)
	self.m_boxParNode:setScale(0.6)
end

function RepayViewScoreCell:refresh(param)
	local prePoint = param.preItemData and param.preItemData.point or 0
    local userPoint = param.curPayPoint
    local curPoint = param.itemData.point
    self.index = param.index
    self.m_pNodeHongBao:removeAllChildren()

    -- 分数显示
    self.m_curPointLbl:setString(tostring(curPoint))
    self:addParticle(false)

    local progressHeight = 26
    if userPoint >= curPoint then
        -- 超过当前档位
        -- 旗子隐藏，显示已开过的箱子，且进度条满
        self.m_curIcon:setVisible(false)
        self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "common11baoxiangkaijin.png"))
        -- self.m_progress:setContentSize(cc.size(RepayViewScoreCellSize.width, progressHeight))
        self.m_progress:setVisible(true)
        self.m_progress:setScaleX(RepayViewScoreCellSize.width/18)
        CCCommonUtilsForLua:call("setSpriteGray", self.m_rewardSp, false)
        CCCommonUtilsForLua:call("setSpriteGray", self.m_rewardSpBg, false)
    elseif userPoint < curPoint and userPoint >= prePoint then
        -- 不足本档位，超过上一档位
        -- 旗子显示，显示为未开过的箱子，且进度条需要判断
        self:addParticle(true)
        self.m_curIcon:setVisible(true)
        self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "common11baoxiangjin.png"))
        -- 进度条
        local offset = curPoint - prePoint
        local length = (userPoint - prePoint)/offset * RepayViewScoreCellSize.width
        if length > 0 then
            self.m_progress:setVisible(true)
            self.m_progress:setScaleX(length/18)
        else
            self.m_progress:setVisible(false)
        end
        CCCommonUtilsForLua:call("setSpriteGray", self.m_rewardSp, false)
        CCCommonUtilsForLua:call("setSpriteGray", self.m_rewardSpBg, false)
    else
        -- 远不足的
        -- 旗子不显示，显示为为开过的箱子，进度条为0
        self.m_curIcon:setVisible(false)
        self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "common11baoxiangjin.png"))
        self.m_progress:setVisible(false)
        CCCommonUtilsForLua:call("setSpriteGray", self.m_rewardSp, true)
        CCCommonUtilsForLua:call("setSpriteGray", self.m_rewardSpBg, true)
    end

    local hasHongBao, rowNums, fromRow, toRow = ProcessImportantData(param.itemData)
    if hasHongBao then 
    	self:AddHongBaoIcon()
    end
end

function RepayViewScoreCell:AddHongBaoIcon()
	-- dump("RepayViewScoreCell:AddHongBaoIcon+++")
    if self.m_pNodeHongBao ~= nil then
		local icon = CCLoadSprite:call("getSF", "leichonghongbao.png")
	    if icon ~= nil then 
	    	local spr = CCLoadSprite:call("createSprite", "leichonghongbao.png")
	    	if spr then 
	    		spr:setScale(0.4, 0.4)
	    		self.m_pNodeHongBao:addChild(spr) 
	    	end
	    else
	    	dump("fail to find hong bao icon+++")
	    end
	end
end

-------------------------------------------- RepayViewScoreCell End --------------------------------------------

-------------------------------------------- RepayViewRewardCell Start --------------------------------------------
local RepayViewRewardCell = class("RepayViewRewardCell", function()
    return CCTableViewCell:new()
end)
local RepayViewRewardCellSize = CCSize(615, 165)
function RepayViewRewardCell:create(param)
	--dump(" RepayViewRewardCell:create(param) ~~~~~~~~")
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""

	ccbiURL = "ccbi/Lua_RepayRewardCellEx.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		print("ActivityBankView loadccb error")
		return false
	end
	self:addChild(nodeccb)
	self.m_nodeccb = nodeccb
	-- dump(self.m_sprBG, " RepayViewRewardCell is: ")
	-- self.m_sprBGSize = self.m_sprBG:getContentSize()
	self.m_btnTxtPosY = self.m_btnTxt:getPositionY()
	self.m_baseNodePosY = self.m_baseNode:getPositionY()
	-- CCCommonUtilsForLua:setButtonTitle(self.m_buyBtn, getLang("101101"))
	-- self.m_hasBuyTxt:setString(getLang("107504"))
	-- self.m_hasBuyTxt:setZOrder(999)
	self.m_pNodeHongBaoIcon:setZOrder(997)
    self.m_btnTxt:setDimensions(RepayViewRewardCellSize.width - 80, 0)

	self.touchFunc = param.touchFunc

  	local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchlayer:setTouchEnabled(true)
    self.m_touchlayer:registerScriptTouchHandler(onTouch)
	self.m_touchlayer:setSwallowsTouches(false)
	self:refresh(param)
    return self
end

--行背景添加特效
function RepayViewRewardCell:createBGParticle()
	-- dump("RepayViewRewardCell:createBGParticle+++")
    local bgNode = cc.Node:create()
	self.bgSize = cc.size(cellBgWidth, cellBgHeight)

    local color={b=0, g=210, r=255}
    local img = CCLoadSprite:call("createScale9Sprite", "scale9ColorFrame.png")
    if img then
        local cbf1 = cc.blendFunc(gl.SRC_ALPHA, gl.ONE) --GL_ONE, can't find
        img:setBlendFunc(cbf1)
        img:setColor(color)
        img:setOpacity(200)
        img:setAnchorPoint(0,0)
        img:setContentSize(cc.size(580, 74))
     	bgNode:addChild(img)
     	bgNode:setScale(0.8, 0.55)
	end
	return bgNode
end

--行背景添加特效
function RepayViewRewardCell:createFGParticle()
	-- dump("RepayViewRewardCell:createFGParticle+++")
    local fgNode = cc.Node:create()
    self.bgSize = cc.size(cellBgWidth, cellBgHeight)
 	for i = 0, 2 do
        local particle = ParticleController:call("createParticle", "PackageSuperValue_"..i, {0, 0})
        fgNode:addChild(particle)
        particle:setScale(0.5, 0.5)
        particle:setContentSize(cc.size(99, 99))
	end
	return fgNode
end

--添加红包
function RepayViewRewardCell:AddHongBaoIcon()
	-- dump("RepayViewRewardCell:AddHongBaoIcon+++")
    local icon = CCLoadSprite:call("getSF", "leichonghongbao.png")
    if icon ~= nil then 
	    local view = Drequire("game.LiBao.Lua_GoldAdCommonFirstView").new()
	    if view then 
	        view:setInfoNodePos(-480, 50)
	        view:setCustomBgSize(400, 150)
	        view:setCustomLableInfo(getLang("9200223"))
	        local spr = CCLoadSprite:call("createSprite", "leichonghongbao.png")
	        view:showOldBtnIcon(false)
	        view:setNewBtnBgIcon(spr)
	        self.m_pNodeHongBaoIcon:addChild(view, 2)
	        self.isHongBaoIconAdded = true
	    end
    else
        dump("error:RepayViewRewardCell hongbao icon is not found+++")
    end
end

function RepayViewRewardCell:refresh(param)
	-- dump(" RepayViewRewardCell:refresh(param) ~~~~~~~ 111111111 ~")
	-- self:setContentSize(RepayViewRewardCellSize)
	self.itemData = param.itemData
	self.m_pNodeHongBaoIcon:removeAllChildren()

	-- dump(self.itemData, "repay view cell data+++")
	self.curPayPoint = param.curPayPoint
	local nums = #self.itemData.rewards
	local rowCount = math.ceil(nums/5)
	-- 70 来自上方 m_baseNode 上方的50， 和下方的20
	local offset = 80 * rowCount + 50 + 10
	-- self.m_sprBG:setContentSize(cc.size(self.m_sprBGSize.width, offset))
	-- self.m_sprBG:setPositionY(0)
	self:setContentSize(cc.size(RepayViewRewardCellSize.width, offset))
	self.m_nodeccb:setPositionY(offset)
	self.m_baseNode:removeAllChildren()
	local hasHongBao, rowNums, fromRow, toRow = ProcessImportantData(self.itemData)
	-- addTestColor(self,12)
	local function isBgNeeded(row)
		if #rowNums == 0 then
			return false
		elseif #rowNums == 1 and fromRow == row then
			return true
		elseif #rowNums == 2 and row >= fromRow and row <= toRow then 
			return true
		end
		return false --其他视为配置错误
	end

	for i =1, nums do
		-- local isNeedBg = isBgNeeded(i)
		-- if isNeedBg then 
		-- 	local bgNode = self:createBGParticle()
		-- 	self.m_baseNode:addChild(bgNode)
		-- 	bgNode:setPosition(cc.p(0, 0 - i * 40))
		-- end
		local posx = 85 + 100*((i-1)%5)
		local posy = -35-(math.ceil(i/5)-1)*80
		local baseNode = self:createItemInfo(self.itemData.rewards[i])
		self.m_baseNode:addChild(baseNode)
		baseNode:setPosition(cc.p(posx, posy))
		baseNode:setTag(i)
		local nameLabel = baseNode:getChildByTag(3)
		if nameLabel then 
			nameLabel:setVisible(false)
		end
		-- if isNeedBg then 
		-- 	local fgNode = self:createFGParticle()
		-- 	self.m_baseNode:addChild(fgNode)
		-- 	fgNode:setPosition(cc.p(30, 0 - (i*40-20)))
		-- end
	end

	local clr = cc.c3b(255, 222, 0)
	local strInfo = getLang("180087", self.itemData.point)
	if self.curPayPoint >= self.itemData.point then
		-- self.m_buyBtn:setVisible(false)
		-- self.m_hasBuyTxt:setVisible(true)
		clr = cc.c3b(0, 255, 0)
		strInfo = strInfo.."("..getLang("107504")..")"
	else
		-- self.m_buyBtn:setVisible(true)
		-- self.m_hasBuyTxt:setVisible(false)
	end
	self.m_btnTxt:setString(strInfo)
	self.m_btnTxt:setColor(clr)

	if hasHongBao then 
		self:AddHongBaoIcon()
	end
end

function RepayViewRewardCell:createCommonItem(itemData, size, parentNode)
	local baseNode = cc.Node:create()
    local itemkuang = CCLoadSprite:call("createSprite", "icon_kuang.png")
    baseNode:addChild(itemkuang)
    local halfSize = size*0.5
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, size, true)

    local iconNode = cc.Node:create()
    baseNode:addChild(iconNode)
    local label_bg = CCLoadSprite:call("createSprite", "W_tongyongjianbian01.png")
    label_bg:setColor(cc.c3b(0,0,0))
    label_bg:setFlipX(true)
    label_bg:setPositionY(15 - halfSize)
    baseNode:addChild(label_bg)
    local numLabel = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    numLabel:setColor(cc.c3b(255, 255, 255))
    numLabel:setPosition(cc.p(halfSize - 5, 15 - halfSize))
    numLabel:setAnchorPoint(cc.p(1, 0.5))
    baseNode:addChild(numLabel)
    LibaoCommonFunc.createItemInfoShow(itemData, iconNode, size - 10, nil, numLabel, nil, parentNode)
    return baseNode
end

function RepayViewRewardCell:createItemInfo(reward)
	local newTbl = {}
    newTbl.type = 0
    newTbl.itemId = reward.itemid
    newTbl.num = reward.count
    if tonumber(reward.type) == RewardTypeConfig.R_EQUIP then
        newTbl.type = 1
    elseif tonumber(reward.type) == RewardTypeConfig.R_DRAGON_SKILL_ID then
    	newTbl.type = 2
    end
    local baseNode = self:createCommonItem(newTbl, 80, self)
	return baseNode
end


function RepayViewRewardCell:onTouchBegan(x, y)
	--dump("RepayViewRewardCell onTouchBegan")
	self.touchItem = nil
	for i =1, #self.itemData.rewards do
		local baseNode = self.m_baseNode:getChildByTag(i)
		local reward = self.itemData.rewards[i]
		if reward and reward.type == RewardTypeConfig.R_GOODS then
			if touchInside(baseNode, x, y) then
				self.touch_x = x
				self.touch_y = y
				self.touchItem = reward
	        	local newPos = self:convertToNodeSpace(cc.p(x, y))
				self.touchFunc(true, self.touchItem, x, y)
				return true
			end
		end
	end
	return false
end

function RepayViewRewardCell:onTouchMoved(x, y)
	--dump("RepayViewRewardCell onTouchBegan")
	if self.touchItem then
		if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
			self.touchFunc(false)
			self.touchItem = false
		end
	end
end
function RepayViewRewardCell:onTouchEnded(x, y)
	--dump("RepayViewRewardCell onTouchBegan")
	if self.touchItem then
		self.touchFunc(false)
		self.touchItem = false
	end
end


----------------------------------------------------------------------------------------
function RepayViewEx:create()
	local view = RepayViewEx.new()
	if view:initView() == false then
		return nil
	end
  	return view
end

function RepayViewEx:getMgrIns()
	local mgrIns = self.m_mgrIns
	if not mgrIns then
		mgrIns = RepayController.getInstance()
		self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function RepayViewEx:initView()
	-- dump("RepayViewEx:initView+++++++")
	CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave1")
	if self:init(true, 0) == false then
		dump("RepayViewEx init error")
    	return false	
	end
	self:setHDPanelFlag(true)
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local ccbiURL = ""
	ccbiURL = "ccbi/Lua_RepayViewEx.ccbi"
	local CustomUtility = Drequire("Editor.CustomUtility")
	local ccbNode = CustomUtility:LoadUi(ccbiURL, self, self, true)
	if ccbNode == nil then
		dump("RepayViewEx loadccb error")
		return false
	end
	self.ccbNode = ccbNode
  	self:addChild(ccbNode)

	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		elseif event == "cleanup" then
			self:onCleanup()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)

	self.repayRewards = self:getMgrIns().repayRewards
 	self.m_startTime = self:getMgrIns().m_startTime
 	self.m_endTime = GlobalDataCtr.changeTime(self:getMgrIns().m_endTime or 0)
 	self.m_newPayPoint = self:getMgrIns().m_newPayPoint
 	self.m_oldPayPoint = self:getMgrIns().m_oldPayPoint
 	self.curPayPoint = self:getMgrIns().m_newPayPoint
 	self.m_faceInfo = self:getMgrIns().m_faceInfo

    -- 标题
    if self:getMgrIns().m_giftType == 4 then
    	self.m_titleLabel:setString(getLang("152254"))
    else
    	self.m_titleLabel:setString(getLang("180079"))
    end

    local descNode = CommonItemDescNode:call("create", "", "", false)
    self:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode
    self.descNode:setPositionX(320)

	self:showSkin(not string.isNilOrEmpty(self.m_faceInfo))
    -- 下方列表
 	self:initRewardList()

    -- 上方点数列表
    self:initPointList()
    -- 中间描述
    local needPoint = 0
    for index, reward in ipairs(self.repayRewards) do
        if self.curPayPoint < reward.point then
            needPoint = reward.point - self.curPayPoint
            --dump(" index is: "..tostring(index).." needPoint is: "..tostring(needPoint))
            self:initListOffset(index, 2)
            if index > 3 then
                index = index - 2
                self:initListOffset(index, 1)
            end
            break
        end
    end
    local text = ""
    if needPoint == 0 then
        text = getLang("133265")  -- 已全部领奖
        self:initListOffset(#self.repayRewards)
    else
        text = getLang("133248", CC_CMDITOA(needPoint)) --133248=再购买{0}金币，就可免费领取更多奖励！
    end
    text = text.."\n"..getLang("101017") --101017=注意：活动期间充值不支持退款。
    self.m_shouldBuyLabel:setString(text)

    self.m_hasBuyLabel:setString(getLang("133247"))  --133247=已购买:
    self.m_listTitleLabel:setString(getLang("105848"))  --105848=活动奖励
    self.m_hasBuyNum:setString(tostring(self.curPayPoint))
    local numSize = self.m_hasBuyNum:getContentSize()
    self.m_hasBuyGold:setPositionX(self.m_hasBuyNum:getPositionX() + numSize.width+5)
    --dump("self.m_faceInfo is: "..tostring(self.m_faceInfo))
    if self.m_faceInfo and self.m_faceInfo ~= "" then
    	local tbl = string.split(self.m_faceInfo, ",")
    	if tbl[1] ~= "" then
		    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(tbl[1])
		    self.m_animShow:addChild(avatarShow)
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

	local picName = "BG_leichong_head.png"
    local spr = CCLoadSprite:call("getSF", picName)
    if spr then 
        spr = CCLoadSprite:call("createSprite",picName)
        spr:setAnchorPoint(0.5,0)
    	self.m_nodeHeaderPic:addChild(spr)
    else
        dump(picName, "error+++:bg icon is not found")
        self.m_nodeHeaderPicOld:setVisible(true)
    end

	if CCCommonUtilsForLua:isFunOpenByKey("new_rank_recharge") then
		self.m_rankListNode:setVisible(false)
	    local par1 = ParticleController:call("createParticle", "Rose_3")
	    self.m_rankListPar:addChild(par1)
	    local par2 = ParticleController:call("createParticle", "VIPGlow_3")
	    self.m_rankListPar:addChild(par2)
	else
		self.m_rankListNode:setVisible(false)
	end
	CCCommonUtilsForLua:setButtonTitle(self.m_buyBtn, getLang("101101"))
	self:showRechargeLegendBtn()

	self:adaptForXS({{node=self.m_buyBtn,offy=Cocos_iPhoneXBottomSpace},
		{node=self.m_bottomLine1,offy=Cocos_iPhoneXBottomSpace}},
		{{node=self.m_bottomBg1,addH=Cocos_iPhoneXBottomSpace}})
		
	utils.attachBackFrom(self,self:getMgrIns():getActId())
    return true
end

function RepayViewEx:onCleanup(  )
end

--显示联盟传奇、王国传奇按钮
function RepayViewEx:showRechargeLegendBtn()
	local show = false
	local function isActivityOver( adId )
		local nowtime = LuaController:call("getWorldTime")
		local obj = ActivityController:call("getInstance"):call("getActObj", adId)
	    if obj then
	        if (nowtime >= obj:getProperty("startTime")  and nowtime < obj:getProperty("endTime")) then
        		return false
	        end
	    end
	    return true
	end
	
	if CCCommonUtilsForLua:isFunOpenByKey("alliance_recharge") then
		if not isActivityOver("57224") then 
			show = true
			RechargeLegendController:setLegendType(Rechare_Legend_Alliance)
		end
	elseif CCCommonUtilsForLua:isFunOpenByKey("kingdom_recharge") then
		if not isActivityOver("57225") then 
			show = true
			RechargeLegendController:setLegendType(Rechare_Legend_Kingdom)
		end
	end

	if show then 
		local par1 = ParticleController:call("createParticle", "Rose_3")
	    self.m_rankListParRechargeLegend:addChild(par1)
	    local par2 = ParticleController:call("createParticle", "VIPGlow_3")
	    self.m_rankListParRechargeLegend:addChild(par2)
	end
	self.m_rankListNodeRechargeLegend:setVisible(false) --fix bug7196:应策划要求隐藏联盟传奇、王国传奇跳转按钮
end

function RepayViewEx:onClickRankListRechargeLegend()
	if RechargeLegendController:getLegendType() == Rechare_Legend_Alliance then
		--dump("alliance_recharge+++")
		PopupViewController:call("removePopupView", self)
		local view = Drequire("game.RechargeLegend.RechargeLegendView"):create()
		PopupViewController:addPopupInView(view)
	elseif RechargeLegendController:getLegendType() == Rechare_Legend_Kingdom then
		--dump("kingdom_recharge+++")
		PopupViewController:call("removePopupView", self)
		local view = Drequire("game.RechargeLegendKingdom.RechargeLegendKingdomView"):create()
		PopupViewController:addPopupInView(view)
	else
		dump("error:no recharge legend fun is on+++")
	end
end

function RepayViewEx:onClickClose()
	self.__close_by_btn__ = true
	PopupViewController:call("removePopupView", self)
end

function RepayViewEx:onEnter()
	--dump("RepayViewEx enter ~~~~~~~~~~~")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update(0)
    self.hasInit = true
end

function RepayViewEx:onExit()
	--dump("RepayViewEx onExit ~~~~~~~~~~~")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    self.hasInit = false
end

function RepayViewEx:update(dt)
    -- body
    local lastTime = self.m_endTime - getWorldTime()
    if lastTime > 0 then
        self.m_timeLeftLbl:setString(format_time(lastTime))
    else
        CCSafeNotificationCenter:call("postNotification", MSG_REPAY_INFO_INIT)
        PopupViewController:call("removePopupView", self)
    end
end

--处理下方奖励部分逻辑
function RepayViewEx:initRewardList()
	if self._rewardViewList then
		self._rewardViewList:reloadData()
	else
        self.rewardCellSize = {}
		local listViewSize = self.m_rewardListNode:getContentSize()

	    local function _touchFunc(beShow, itemData, x, y)
        	if beShow then
        		self.descNode:setVisible(true)

				local name = CCCommonUtilsForLua:getPropById(itemData.itemid, "name")
				local content = CCCommonUtilsForLua:getPropById(itemData.itemid, "description")
				self.descNode:call("setItemNameAndContent", getLang(name), getLang(content))
				local contentSize = self.descNode:getContentSize()
				self.descNode:setPositionY(y + contentSize.height*0.5)
        	else
        		self.descNode:setVisible(false)
        	end
	    end

		local function createFunc(index)
	        local item = RepayViewRewardCell.new()
	        return item:create({
	        	itemData = self.repayRewards[index + 1],
	        	curPayPoint = self.curPayPoint,
	        	touchFunc	= _touchFunc,
	        })
	    end

	    local function refreshFunc(cell, index)
	        cell:refresh({
	        	itemData = self.repayRewards[index + 1],
	        	curPayPoint = self.curPayPoint,
	        	})
	    end

	    local function cellSizeFunc(view, index)
            return self:getRewardListCellSize(index+1)
	    	-- local nums = #(self.repayRewards[index+1].rewards)
	    	-- if nums < 3 then
	    	-- 	nums = 3
	    	-- end
	    	-- return cc.size(RepayViewRewardCellSize.width, RepayViewRewardCellSize.height + 36 * (nums -3))
	    end

	    local function _numFunc()
	    	return #self.repayRewards
	    end

		self._rewardViewList = require("game.utility.TableViewExt").new({
	        size        = listViewSize,
	        direction   = kCCScrollViewDirectionVertical,
	        createFunc  = createFunc,
	        refreshFunc = refreshFunc,
	        numFunc     = _numFunc,
	        cellSize    = RepayViewRewardCellSize,
	        cellSizeFunc = cellSizeFunc,
            -- scrollFunc = function()
            --     self:SyncAllList(2)
            -- end,
	    })
	    self.m_rewardListNode:addChild(self._rewardViewList)
        self.rewardListStartMaxOffset = self._rewardViewList:maxContainerOffset()
        self.rewardListStartMinOffset = self._rewardViewList:minContainerOffset()
	    self.m_rewardListSize = listViewSize
	end
end

function RepayViewEx:getRewardListCellSize(index)
    if index < 1 then
        index = 1
    end
    if not self.rewardCellSize[index] then
        local nums = #(self.repayRewards[index].rewards)
		local rowCount = math.ceil(nums/5)
		local offset = 80 * rowCount + 50 + 10
        self.rewardCellSize[index] = cc.size(RepayViewRewardCellSize.width, offset )
    end
    return self.rewardCellSize[index]
end

--处理上方点数部分逻辑
function RepayViewEx:initPointList()
    if self._pointViewList then
        self._pointViewList:reloadData()
    else
        local listViewSize = self.m_stepList:getContentSize()

        local function createFunc(index)
            local item = RepayViewScoreCell.new()
            return item:create({
                itemData = self.repayRewards[index + 1],
                preItemData = self.repayRewards[index],
                curPayPoint = self.curPayPoint,
                index = index + 1,
            })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.repayRewards[index + 1],
                preItemData = self.repayRewards[index],
                curPayPoint = self.curPayPoint,
                index = index + 1,
                })
        end

        local function _touchFunc(cell)
        	self:initListOffset(cell.index, 2)
        end

        local function _numFunc()
            return #self.repayRewards
        end
        self._pointViewList = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionHorizontal,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = _numFunc,
            cellSize    = RepayViewScoreCellSize,
            touchFunc 	= _touchFunc,
            -- scrollFunc = function()
            --     self:SyncAllList(1)
            -- end,
        })

        self.m_stepList:addChild(self._pointViewList)
        -- self._pointViewList:setTouchEnabled(false)
        self.pointListStartMaxOffset = self._pointViewList:maxContainerOffset()
        self.pointListStartMinOffset = self._pointViewList:minContainerOffset()
        self.m_stepListSize = listViewSize
    end
end

function RepayViewEx:initListOffset(index, useType)
    -- 下方list偏移, useType 1则为point调整，2则为reward调整，其余(包括nil)都调整
    index = index
    if useType == 2 or useType == nil then 
        local _rewardViewListOffset = self.rewardListStartMinOffset
        local rewardOffset = _rewardViewListOffset.y
        if index > 1 then
            local num = math.floor(index)
            for i = 1, num -1 do
                rewardOffset = rewardOffset + self:getRewardListCellSize(i).height
            end
            if index > num then
                rewardOffset = rewardOffset + self:getRewardListCellSize(num+1).height * (index - num)
            end
            if rewardOffset > self.rewardListStartMaxOffset.y then
                rewardOffset = self.rewardListStartMaxOffset.y
            elseif rewardOffset < self.rewardListStartMinOffset.y then
                rewardOffset = self.rewardListStartMinOffset.y
            end
        end

        self._rewardViewList:setContentOffset(cc.p(_rewardViewListOffset.x, rewardOffset))
    end

    if useType == 1 or useType == nil then
        -- 上方point偏移
        local pointListOffset = self.pointListStartMaxOffset
        local pointOffset = pointListOffset.x - RepayViewScoreCellSize.width*(index-1)
        if pointOffset > self.pointListStartMaxOffset.x then
            pointOffset = self.pointListStartMaxOffset.x
        elseif pointOffset < self.pointListStartMinOffset.x then
            pointOffset = self.pointListStartMinOffset.x
        end
        self._pointViewList:setContentOffset(cc.p(pointOffset, pointListOffset.y))
    end
end

function RepayViewEx:SyncAllList(useType)
    -- useType 1 使用pointList, 其他:使用下方滑动
    if not self.hasInit then
        return
    end
    if self.syncAllListType ~= nil then
        -- 因同步俩个list，可能会导致循环调用，故而加上一个结束函数
        dump("self.syncAllListType is not nil ~~~~~~~~~")
        return
    end
    self.syncAllListType = useType
    
    if useType == 1 then
        local pointListOffset = self._pointViewList:getContentOffset()
        local offset = self.pointListStartMaxOffset.x - pointListOffset.x
        local index = offset/RepayViewScoreCellSize.width + 1
        -- 差位同步
        index = index + 2
        self:initListOffset(index, 2)
    else
        local _rewardViewListOffset = self._rewardViewList:getContentOffset()
        local offset = _rewardViewListOffset.y - self.rewardListStartMinOffset.y
        local index = 0
        while (0 < offset) do
            local height = self:getRewardListCellSize(index + 1).height
            if height <= offset then
                offset = offset - height
                index = index + 1
            else
                index = index + offset/height
                offset = 0
            end
        end
        index = index + 1
        -- 差位同步
        index = index - 2
        self:initListOffset(index, 1)
    end
    self.syncAllListType = nil
end

function RepayViewEx:onHelpBtnClick()
    local view = TipsView:call("create", getLang("133249"), 0)
    PopupViewController:addPopupView(view)
end

function RepayViewEx:onClickRankList()
	local _endTime = self.m_endTime
	PopupViewController:call("removePopupView", self)
	local data = {
		titleName = getLang("9450310"),		-- 9450310=累计充值全服排行榜
		view1 = {
			viewType = 1,  -- 1,排名，2奖励
			viewInfoMsg = "paytotal.ranking", 		-- 拉取消息
			viewHideMsg = "paytotal.hideking",		-- hide名字消息
			endTime = _endTime,
			btnName = getLang("140477"),
		},
		view2 = {
			viewType = 2,  -- 1,排名，2奖励
			viewInfoMsg = "paytotal.global.reward", 		-- 拉取消息
			btnName = getLang("140041"),
		},
	}
	
	local view = Drequire("game.rank.ActivityRankListView"):create(data)
	PopupViewController:addPopupInView(view)
end

--点击充值按钮
function RepayViewEx:onBuyBtnClick()
	PopupViewController:comFunc("removeLastPopupView", 0)
	LiBaoController.getInstance():showLiBaoView("showGoldBuyPanel")
end

function RepayViewEx:showSkin(isShow)
	if self.m_layoutShowSkin == isShow then
		return
	end

	self.m_layoutShowSkin = isShow
	self.m_nodeHeaderPic:setVisible(isShow)
	local th = 215
	self:_offsetTop(isShow and 0 or th)
	if not isShow then
		local ts = self.m_rewardListNode:getContentSize()
		self.m_rewardListNode:setContentSize(cc.size(ts.width,ts.height + th))
		self.m_nodeRwdBg:setPreferredSize(cc.size(ts.width,ts.height + th))

		local close_btns = {self.m_closeBtn,self.m_closeBtnSpr}
		local off_p = cc.p(14,12)
		for _,v in ipairs(close_btns) do
			local po = cc.p(v:getPosition())
			v:setPosition(cc.p(po.x + off_p.x,po.y + off_p.y))
		end
	end
end

function RepayViewEx:_offsetTop(t_y)
	if (not self.m_now_off_y and t_y == 0) or self.m_now_off_y == t_y then
		return
	end
	self.m_now_off_y = t_y

	local off_nodes = self.m_off_nodes
	if not off_nodes then
		off_nodes = {{self.m_center_root,1}, {self.m_rwd_root,1},{self.m_closeNode,-1}}
		self.m_off_nodes = off_nodes

		for _,v in ipairs(off_nodes) do
			v[1].m_origin_y_ = v[1]:getPositionY()
		end
	end

	for _,v in ipairs(off_nodes) do
		v[1]:setPositionY(v[1].m_origin_y_ + v[2] * t_y)
	end
end

return RepayViewEx

