local RepayView = class("RepayView",
    function()
        return PopupBaseView:create()
    end
)
RepayView.__index = RepayView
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
local RepayViewScoreCellSize = CCSize(100, 135)
function RepayViewScoreCell:create(param)
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""

	ccbiURL = "ccbi/Lua_RepayPointCell.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		return false
	end
	self:setContentSize(RepayViewScoreCellSize)
	self:addChild(nodeccb)
    self:refresh(param)
    return self
end

function RepayViewScoreCell:refresh(param)
	local prePoint = param.preItemData and param.preItemData.point or 0
    local userPoint = param.curPayPoint
    local curPoint = param.itemData.point
    self.index = param.index
    self.m_pNodeHongBao:removeAllChildren()

    -- 分数显示
    self.m_curPointLbl:setString(tostring(curPoint))

    local progressHeight = 26
    if userPoint > curPoint then
        -- 超过当前档位
        -- 旗子隐藏，显示已开过的箱子，且进度条满
        self.m_curIcon:setVisible(false)
        self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "quest_box.png"))
        -- self.m_progress:setContentSize(cc.size(RepayViewScoreCellSize.width, progressHeight))
        self.m_progress:setVisible(true)
        self.m_progress:setScaleX(RepayViewScoreCellSize.width/18)
        CCCommonUtilsForLua:call("setSpriteGray", self.m_rewardSp, false)
    elseif userPoint < curPoint and userPoint >= prePoint then
        -- 不足本档位，超过上一档位
        -- 旗子显示，显示为未开过的箱子，且进度条需要判断
        self.m_curIcon:setVisible(true)
        self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "item302.png"))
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
    else
        -- 远不足的
        -- 旗子不显示，显示为为开过的箱子，进度条为0
        self.m_curIcon:setVisible(false)
        self.m_rewardSp:setSpriteFrame(CCLoadSprite:call("loadResource", "item302.png"))
        self.m_progress:setVisible(false)
        CCCommonUtilsForLua:call("setSpriteGray", self.m_rewardSp, true)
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
local RepayViewRewardCellSize = CCSize(500, 165)
function RepayViewRewardCell:create(param)
	dump(" RepayViewRewardCell:create(param) ~~~~~~~~")
	--初始化界面
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""

	ccbiURL = "ccbi/Lua_RepayRewardCell.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		return false
	end
	self:addChild(nodeccb)
	self.m_nodeccb = nodeccb
	-- dump(self.m_sprBG, " RepayViewRewardCell is: ")
	self.m_sprBGSize = self.m_sprBG:getContentSize()
	self.m_btnTxtPosY = self.m_btnTxt:getPositionY()
	self.m_baseNodePosY = self.m_baseNode:getPositionY()
	-- CCCommonUtilsForLua:setButtonTitle(self.m_buyBtn, getLang("101101"))
	-- self.m_hasBuyTxt:setString(getLang("107504"))
	self.m_hasBuyTxt:setZOrder(999)
	self.m_pNodeHongBaoIcon:setZOrder(997)
    self.m_btnTxt:setDimensions(RepayViewRewardCellSize.width - 20, 0)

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
	-- 70 来自上方 m_baseNode 上方的50， 和下方的20
	local offset = 40 * nums + 60
	self.m_sprBG:setContentSize(cc.size(self.m_sprBGSize.width, offset))
	self.m_sprBG:setPositionY(0)
	self:setContentSize(cc.size(RepayViewRewardCellSize.width, offset))
	self.m_nodeccb:setPositionY(offset)
	self.m_baseNode:removeAllChildren()
	local hasHongBao, rowNums, fromRow, toRow = ProcessImportantData(self.itemData)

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
		local isNeedBg = isBgNeeded(i)
		if isNeedBg then 
			local bgNode = self:createBGParticle()
			self.m_baseNode:addChild(bgNode)
			bgNode:setPosition(cc.p(0, 0 - i * 40))
		end

		local baseNode = self:createItemInfo(self.itemData.rewards[i])
		self.m_baseNode:addChild(baseNode)
		baseNode:setPosition(cc.p(0, 0 - i * 40))
		baseNode:setTag(i)
		local nameLabel = baseNode:getChildByTag(3)
		if nameLabel then 
			nameLabel:setDimensions(cellBgWidth, 0)
		end

		if isNeedBg then 
			local fgNode = self:createFGParticle()
			self.m_baseNode:addChild(fgNode)
			fgNode:setPosition(cc.p(30, 0 - (i*40-20)))
		end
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

function RepayViewRewardCell:createItemInfo(reward)
	local baseNode = cc.Node:create()
	baseNode:setContentSize(cc.size(350, 40))
	local newTbl = {}
    newTbl.type = 0
    newTbl.itemId = reward.itemid
    newTbl.num = reward.count
    if tonumber(reward.type) == RewardTypeConfig.R_EQUIP then
        newTbl.type = 1
    end
	LibaoCommonFunc.createItemInfoNode(baseNode, newTbl, 320, 40)
	return baseNode
end


function RepayViewRewardCell:onTouchBegan(x, y)
	dump("RepayViewRewardCell onTouchBegan")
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
	dump("RepayViewRewardCell onTouchBegan")
	if self.touchItem then
		if cc.pGetDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 20 then
			self.touchFunc(false)
			self.touchItem = false
		end
	end
end
function RepayViewRewardCell:onTouchEnded(x, y)
	dump("RepayViewRewardCell onTouchBegan")
	if self.touchItem then
		self.touchFunc(false)
		self.touchItem = false
	end
end

-- function RepayViewRewardCell:onBuyBtnClick()
-- 	PopupViewController:comFunc("removeLastPopupView", 0)
-- 	local dict = CCDictionary:create()
-- 	dict:setObject(CCString:create("GoldExchangeView_NEW"), "name")
-- 	LuaController:call("openPopViewInLua", dict)
-- end
-------------------------------------------- RepayViewRewardCell End --------------------------------------------

function RepayView:create()
	local view = RepayView.new()
	if view:initView() == false then
		return nil
	end
  	return view
end

function RepayView:initView()
	if self:init(true, 0) == false then
		dump("RepayView init error")
    	return false	
	end
	self:setHDPanelFlag(true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 8, true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 101, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 500, true)
    CCLoadSprite:call("loadDynamicResourceByName", "ActivityPage_face")
	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local  proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/Lua_RepayView.ccbi"
  	local ccbNode = CCBReaderLoad(ccbiURL,proxy, self)
	if ccbNode == nil then
		dump("RepayView loadccb error")
		return false
	end
	self.ccbNode = ccbNode
	local realSize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(realSize)
  	self:addChild(ccbNode)
	if self.m_bIsPad then
  		ccbNode:setScale(2.4)
        ccbNode:setPosition(cc.p((realSize.width-640)*0.5, (realSize.height-852)*0.5))
  	else
  		local extH = self:call("getExtendHeight")
  		ccbNode:setPositionY(extH)
  		local bottomY = self.m_bottomNode:getPositionY() - extH
  		self.m_bottomNode:setPositionY(bottomY)
  		local size = self.m_rewardListNode:getContentSize()
  		self.m_rewardListNode:setContentSize(CCSize(size.width, size.height + extH))
  	end
	local offset = self.m_wall_baseNode:getPositionY() - self.m_bottomNode:getPositionY()

	-- self.m_wall_baseNode:setScaleX(0.85)
	addWrapSprite(self.m_wall_baseNode, "activity1_wall.png", offset)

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
  	-- self:registerTouchFuncs()

	self.repayRewards = RepayController.getInstance().repayRewards
 	self.m_startTime = RepayController.getInstance().m_startTime
 	self.m_endTime = GlobalDataCtr.changeTime(RepayController.getInstance().m_endTime)
 	self.m_newPayPoint = RepayController.getInstance().m_newPayPoint
 	self.m_oldPayPoint = RepayController.getInstance().m_oldPayPoint
 	self.curPayPoint = RepayController.getInstance().m_newPayPoint
 	self.m_faceInfo = RepayController.getInstance().m_faceInfo

 	-- dump(self.repayRewards, "self.repayRewards is+++: ", 10)
 	-- dump(self.m_startTime, "self.m_startTime is: ", 10)
 	-- dump(self.m_endTime, "self.m_endTime is: ", 10)
 	-- dump(self.curPayPoint, "self.curPayPoint is: ", 10)
    -- 标题
    if RepayController.getInstance().m_giftType == 4 then
    	self.m_titleLabel:setString(getLang("152254"))
    else
    	self.m_titleLabel:setString(getLang("180079"))
    end

    local descNode = CommonItemDescNode:call("create", "", "", false)
    self:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode
    self.descNode:setPositionX(320)

    -- 下方列表
 	self:initRewardList()

    -- 上方点数列表
    self:initPointList()
    -- 中间描述
    local needPoint = 0
    for index, reward in ipairs(self.repayRewards) do
        if self.curPayPoint < reward.point then
            needPoint = reward.point - self.curPayPoint
            dump(" index is: "..tostring(index).." needPoint is: "..tostring(needPoint))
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
    dump("self.m_faceInfo is: "..tostring(self.m_faceInfo))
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

	if CCCommonUtilsForLua:isFunOpenByKey("new_rank_recharge") then
		self.m_rankListNode:setVisible(true)
	    local par1 = ParticleController:call("createParticle", "Rose_3")
	    self.m_rankListPar:addChild(par1)
	    local par2 = ParticleController:call("createParticle", "VIPGlow_3")
	    self.m_rankListPar:addChild(par2)
	else
		self.m_rankListNode:setVisible(false)
	end
	CCCommonUtilsForLua:setButtonTitle(self.m_buyBtn, getLang("101101"))
	self:showRechargeLegendBtn()
    return true
end

--显示联盟传奇、王国传奇按钮
function RepayView:showRechargeLegendBtn()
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
	self.m_rankListNodeRechargeLegend:setVisible(show)
end

function RepayView:onCleanup(  )
	
end

function RepayView:onClickRankListRechargeLegend()
	if RechargeLegendController:getLegendType() == Rechare_Legend_Alliance then
		dump("alliance_recharge+++")
		PopupViewController:call("removePopupView", self)
		local view = Drequire("game.RechargeLegend.RechargeLegendView"):create()
		PopupViewController:addPopupInView(view)
	elseif RechargeLegendController:getLegendType() == Rechare_Legend_Kingdom then
		dump("kingdom_recharge+++")
		PopupViewController:call("removePopupView", self)
		local view = Drequire("game.RechargeLegendKingdom.RechargeLegendKingdomView"):create()
		PopupViewController:addPopupInView(view)
	else
		dump("error:no recharge legend fun is on+++")
	end
end

function RepayView:onClickClose()
	self.__close_by_btn__ = true
	PopupViewController:call("removePopupView", self)
end

function RepayView:onEnter()
	dump("RepayView enter ~~~~~~~~~~~")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self:update(0)
    self.hasInit = true
end

function RepayView:onExit()
	dump("RepayView onExit ~~~~~~~~~~~")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
    self.hasInit = false
end

function RepayView:update(dt)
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
function RepayView:initRewardList()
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

function RepayView:getRewardListCellSize(index)
    if index < 1 then
        index = 1
    end
    if not self.rewardCellSize[index] then
        local nums = #(self.repayRewards[index].rewards)
        self.rewardCellSize[index] = cc.size(RepayViewRewardCellSize.width, 40 * nums + 64 )
    end
    return self.rewardCellSize[index]
end

--处理上方点数部分逻辑
function RepayView:initPointList()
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

function RepayView:initListOffset(index, useType)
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

function RepayView:SyncAllList(useType)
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

function RepayView:onHelpBtnClick()
    local view = TipsView:call("create", getLang("133249"), 0)
    PopupViewController:addPopupView(view)
end

function RepayView:onClickRankList()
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
function RepayView:onBuyBtnClick()
	PopupViewController:comFunc("removeLastPopupView", 0)
	local dict = CCDictionary:create()
	dict:setObject(CCString:create("GoldExchangeView_NEW"), "name")
	LuaController:call("openPopViewInLua", dict)
end

return RepayView

