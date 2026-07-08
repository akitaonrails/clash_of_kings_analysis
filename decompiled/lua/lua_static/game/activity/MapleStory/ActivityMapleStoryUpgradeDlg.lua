local ActivityMapleStoryConfig = require("game.activity.MapleStory.ActivityMapleStoryConfig").getInstance()
local ActivityMapleStoryUpgradeDlg = class("ActivityMapleStoryUpgradeDlg",
    function()
        return PopupBaseView:create()
    end
)
ActivityMapleStoryUpgradeDlg.__index = ActivityMapleStoryUpgradeDlg

function ActivityMapleStoryUpgradeDlg:create()
    local view = ActivityMapleStoryUpgradeDlg.new()
    Drequire("game.activity.MapleStory.ActivityMapleStoryUpgradeDlg_ui"):create(view)
	self.actCtl = require("game.activity.MapleStory.ActivityMapleStoryCtl").getInstance()
    if view:initView() then
        return view
    end
    return nil
end

function ActivityMapleStoryUpgradeDlg:initView()
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
	self.isGetData = false
	self.m_showPowerAni = false
	-- self.ui.m_lblDesc:setDimensions(500, 0)
	-- self.ui.m_lblDesc:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
	-- self.ui.m_lblDesc:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
	self.ui.m_pLabelLevelMax:setVisible(false)
    self.ui.m_pNodeEffect:setVisible(false)
	local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(CCSize(520, 100))
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(-260, -160))
	scrollView:setAnchorPoint(cc.p(0, 0))
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    -- scrollView:setClippingToBounds(false)
    -- scrollView:setBounceable(false)
    self.ui.m_lblDesc:getParent():addChild(scrollView)
    self.m_scrollView = scrollView
	self.ui.m_lblDesc:setString("")

	self.lblTxt = cc.LabelTTF:create("", "Helvetica", 20)
	self.lblTxt:setColor(cc.c3b(251,235,187))
	self.lblTxt:setPosition(cc.p(0, 0))
	self.lblTxt:ignoreAnchorPointForPosition(false)
	self.lblTxt:setAnchorPoint(cc.p(0, 0))
	self.lblTxt:setString("")
	self.lblTxt:setDimensions(cc.size(520, 0))
	self.lblTxt:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
	self.lblTxt:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_BOTTOM)
	scrollView:addChild(self.lblTxt)

	self:setUpLevelSpine()

	self.isAction = false 
    return true
end


function ActivityMapleStoryUpgradeDlg:setUpLevelSpine()
	local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
	local skin_file = rootPath.."sk_ActivityMapleStory_upLevel.atlas"--"LiBao_sh_test.lua"--
	local skin_json = rootPath.."skinparticle/ActivityMapleStory_upLevel.json"
	-- dump("dVowView:onGetWishResult is: ")
	if cc.FileUtils:getInstance():isFileExist(skin_json) then
		local animationObj = IFSkeletonAnimation:call("create", skin_json, skin_file)
		
		if animationObj then
			self.upLevelSpine = animationObj
			--animationObj:setAnimation(0, "animation", true)
			self.ui.m_pNodeSpine:addChild(animationObj)
		end 
	end 
end 
function ActivityMapleStoryUpgradeDlg:upgradeTreasureSucc(data)
	if data == nil then
		return
	end
	local tbl = dictToLuaTable(data) or {}

	if next(tbl) then
		self.info = tbl
		self:refreshView()
	end
end

function ActivityMapleStoryUpgradeDlg:refreshPower(nowPower,nextPower)
    
	self.ui.m_pLabelNowPower:setString("")
	self.ui.m_pLabelAddPower:setString("")
    self.ui.m_pLabelNowPower:setString(nowPower)

	if nextPower ~= "" then 

		local addPower = tonumber(nextPower) - tonumber(nowPower)
		if addPower > 0 then
			self.ui.m_pLabelAddPower:setString(" +"..addPower)
		end 

	    local len = self.ui.m_pLabelNowPower:getContentSize().width
		local len1 = self.ui.m_pLabelAddPower:getContentSize().width
		local width = len + len1 + 80
		self.ui.m_pLabelAddPower:setPositionX(self.ui.m_pLabelNowPower:getPositionX() + len)
		self.ui.m_pNodePower:setPositionX( - width/2)
		
	else
		local len = self.ui.m_pLabelNowPower:getContentSize().width
		local width = len  + 80
		self.ui.m_pNodePower:setPositionX( - width/2)
	end 
	
	if PowerCtrl:isOpenUpgradeFlyPower() then
		if self.m_showPowerAni == true then
			local subPower = nowPower - self.curPower
			PowerCtrl:getInstance():showPowerAni(self, subPower)
		end
		self.curPower = nowPower
	end
	self.m_showPowerAni = false
end 
function ActivityMapleStoryUpgradeDlg:setUpgrateView(params)
	if params == nil then
		return
	end
	self.data = params

	self.ui.m_lblTitle:setString(getLang("52792725"))
	if params.icon ~= "" then
		self.ui.m_sprTreasure:setSpriteFrame(CCLoadSprite:call("loadResource", params.icon..".png"))

		local height = self.ui.m_sprTreasure:getContentSize().height
		if height > 180 then
			self.ui.m_sprTreasure:setScale(180.0/self.ui.m_sprTreasure:getContentSize().height)
		end
	end

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUpgrade, getLang("102104"))
	self.ui.m_lblName:setString(getLang(params.name))

	--消耗
	self.ui.m_lblCount:setString(string.format("%s / %s", params.curValue, params.treasure_exp))
	if tonumber(params.curValue) >= tonumber(params.treasure_exp) then
		self.ui.m_lblCount:setColor(cc.WHITE)
		self.ui.m_btnUpgrade:setEnabled(true)
	else
		self.ui.m_lblCount:setColor(cc.RED)
		self.ui.m_btnUpgrade:setEnabled(false)
	end
	self.ui.m_sprNeed:setSpriteFrame(CCLoadSprite:call("loadResource", params.icon.."_icon.png"))
	self.ui.m_sprNeed:setScaleX(25.0/self.ui.m_sprNeed:getContentSize().width)
	self.ui.m_sprNeed:setScaleY(25.0/self.ui.m_sprNeed:getContentSize().height)
	self.ui.m_sprNeed:setPositionX(self.ui.m_lblCount:getPositionX() - self.ui.m_lblCount:getContentSize().width/2 - 30)

	local arrEffect = {}
	local nextLv = params.level+1
	local nextId = ActivityMapleStoryConfig:getTreasureConfigByLv(params.base_id, nextLv)
	if nextId ~= "" and nextId ~= nil then
		self.ui.m_pNodeTittle:setVisible(true)
		self.ui.m_nodeNeed:setVisible(true)
		self.ui.m_pLabelLevelMax:setVisible(false)
		local nextData = ActivityMapleStoryConfig:getTreasureConfig(nextId)
		self.ui.m_lblTName:setString(getLang("102136"))
		self.ui.m_lblTName:setPositionX(-260)
		self.ui.m_lblCurLv:setString(string.format("Lv.%s", params.level))
		self.ui.m_lblNextLv:setString(string.format("Lv.%s", nextData.level))
		local nextEffect = string.split(nextData.effect, "|")
		local curEffectValue = string.split(params.effect_num, "|")
		local nextEffectValue = string.split(nextData.effect_num, "|")
		for i = 1, #nextEffect do
			local dataTemp = {}
			dataTemp["isMax"] = false
			dataTemp["effect"] = nextEffect[i]
			if curEffectValue[i] == "" then
				dataTemp["cur_num"] = "0"
			else
				dataTemp["cur_num"] = curEffectValue[i]
			end
			dataTemp["next_num"] = nextEffectValue[i]
			table.insert(arrEffect, dataTemp)
		end
		self:refreshPower(params.power,nextData.power)
	
		 if self.isAction then 
			local  flyNode = self:flyNumAtBuild(tonumber(nextData.power) - tonumber(params.power) ,cc.c3b(18,195,38),ccp(0,0),100)
			self.ui.m_pNodePowerRoot:addChild(flyNode)
		 end 
		
	else --没有找到下一等级数据视为最大等级
        self.ui.m_pNodeTittle:setVisible(false)
		self.ui.m_nodeNeed:setVisible(false)
		self.ui.m_pLabelLevelMax:setVisible(true)
		local curEffect = string.split(params.effect, "|")
		local curEffectValue = string.split(params.effect_num, "|")
		for i = 1, #curEffect do
			local dataTemp = {}
			dataTemp["isMax"] = true
			dataTemp["effect"] = curEffect[i]
			if curEffectValue[i] == "" then
				dataTemp["cur_num"] = "0"
			else
				dataTemp["cur_num"] = curEffectValue[i]
			end
			dataTemp["next_num"] = "0"
			table.insert(arrEffect, dataTemp)
		end
		self:refreshPower(params.power,"")
		self.ui.m_btnUpgrade:setEnabled(false)
	end

	self.ui:setTableViewDataSource("m_tableView", arrEffect)
    
	if self.upLevelSpine and self.isAction then 
		self.upLevelSpine:setAnimation(0, "animation", false)
	end 
	self.isAction = true
end


function ActivityMapleStoryUpgradeDlg:flyNumAtBuild(num,color,pos,offestY)

	local function recursiveFadeOut(node, duration)
		node:runAction(cc.FadeOut:create(duration))
		local children = node:getChildren()
		for _, child in ipairs(children) do
			recursiveFadeOut(child, duration)
		end
	end

	local function getResTextNode(num,color, pos)
	   -- body
	   local fontNode =  cc.Node:create()
	   fontNode:setPosition(ccp(pos.x,pos.y))

	   local bg = CCLoadSprite:call("createSprite","icon_ms_power_bg1.png")
	   bg:setScaleX(0.5)
	   fontNode:addChild(bg)


	   local spr = CCLoadSprite:call("createSprite","icon_mxd_power.png")
	   spr:setScale(0.35)
	   spr:setAnchorPoint(ccp(1,0.5))
	   fontNode:addChild(spr)

	 
	   local lbl = CCLabel:create()
	   lbl:setSystemFontSize(20)
	   lbl:setAnchorPoint(cc.p(0, 0.5))
	   lbl:setColor(color)
	   lbl:setString("+"..num)
	   fontNode:addChild(lbl)


	
	   local function callBack()
		   fontNode:stopAllActions()
		   fontNode:removeFromParent()
		 
	   end
   
	   local moveto = cc.MoveTo:create(1, cc.p(pos.x, pos.y + offestY))
	   local func = cc.CallFunc:create(callBack)
	  -- local fade_out = cc.FadeOut:create(0.3)
	   recursiveFadeOut(fontNode, 1.5)
	   local sequence = cc.Sequence:create(moveto,func)
	   fontNode:runAction(sequence)
	   

	   return fontNode
   end 

   return getResTextNode(num,color, pos)
	  
end 
function ActivityMapleStoryUpgradeDlg:setInfoView(params)
	self.ui.m_lblTitle:setString(getLang("52792734"))
	self.ui.m_nodeNeed:setVisible(false)
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnUpgrade, getLang("101274"))
	if next(params) then
		self.data = params

		--图片
		if params.icon ~= "" then
			self.ui.m_sprTreasure:setSpriteFrame(CCLoadSprite:call("loadResource", params.icon..".png"))
			local height = self.ui.m_sprTreasure:getContentSize().height
			if height > 180 then
				self.ui.m_sprTreasure:setScale(180.0/self.ui.m_sprTreasure:getContentSize().height)
			end
		end

		--名字
		self.ui.m_lblCurLv:setString("")
		self.ui.m_lblTName:setString("")
	    self.ui.m_lblName:setColor(ccc3(251, 235, 187))
        
		 self.ui.m_lblName:setString(getLang(params.name))
		--等级
		self.ui.m_lblNextLv:setString(string.format("Lv.%s", params.level))
		self.ui.m_lblNextLv:setColor(cc.WHITE)

		--描述
		self.lblTxt:setString(getLang(params.desc))
	    self.ui.m_pNodeEffect:setVisible(true)
		--self.lblTxt:setString("如果你频繁地遍历整个Map，并且每次都需要排序键，这可能会影响性能。在这种情况下，考虑是否有必要每次都排序键，或者是否可以通过其他方式（例如，使用其他数据结构）来优化你的数据访问模式")
		self.lblTxt:setVisible(true)
		local txtH = self.lblTxt:getContentSize().height
		self.m_scrollView:setContentSize(cc.size(520, txtH))
		self.m_scrollView:setContentOffset(cc.p(0, 100 - txtH))

		self:refreshPower(params.power,"")
		--效果
		local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(params.effect))
		local curValue = DataController.LuaEffectController:getEffectFormatStr(params.effect, params.effect_num or "0")

		self.ui.m_pLabelEffectNum:setString(curValue)
		self.ui.m_pLabelEffectName:setString(desc)
	end
end

function ActivityMapleStoryUpgradeDlg:setCloseCallback(callback)
    -- body
    self.m_callback = callback
end

function ActivityMapleStoryUpgradeDlg:onCloseButtonClick()
    PopupViewController:call("removePopupView", self)
end


function ActivityMapleStoryUpgradeDlg:onBtnUpgradeClick()
	if next(self.data) then
		if self.data.show_type == ActivityMapleStoryTreasureType.TREASURE_BOOK then
			self:onCloseButtonClick()
		else
			if not self.isGetData then
				self.actCtl:sendCmdTreasureUp(self.data.mapId, self.data.configId)
				self.isGetData = true
			end
		end
	end
end

function ActivityMapleStoryUpgradeDlg:upgradeSucc(data)
	self.m_showPowerAni = true
	self.isGetData = false
	if next(self.actCtl.editInfo) then
		self.info = self.actCtl.editInfo
	else
		return
	end

	for i = 1, #self.info.treasureArray do
		local cfgId = self.info.treasureArray[i].configId
		local cfgBaseId = self.info.treasureArray[i].baseConfigId
		if cfgBaseId == self.data.base_id then
			--宝藏图标名字的配置
			local data = ActivityMapleStoryConfig:getTreasureConfig(cfgId)
			data["configId"] = cfgId
			data["mapId"] = self.info.configId
			data["curValue"] = self.info.treasureArray[i].curValue or "0"
			--坐标&宽度配置
			local posXYCfg = ActivityMapleStoryConfig:getTreasurePosWHConfig(cfgBaseId)
			if next(posXYCfg) then
				local pos = string.split(posXYCfg.position,";")
				data["x"] = pos[1] or 0
				data["y"] = pos[2] or 0
				local size = string.split(posXYCfg.LW,";")
				data["w"] = size[1] or 1
				data["h"] = size[2] or 1
				data["parent"] = self.ui.m_nodeBoardList
				data["show_type"] = ActivityMapleStoryTreasureType.TREASURE_NORMAL
			end
			self:setUpgrateView(data)
			break
		end
	end
end

function ActivityMapleStoryUpgradeDlg:onEnter()
    registerScriptObserver(self, self.upgradeSucc, "MsgActivityMapleStoryTreasureUp")
end

function ActivityMapleStoryUpgradeDlg:onExit()
	self:stopAllActions()
	unregisterScriptObserver(self, "MsgActivityMapleStoryTreasureUp")
   if self.m_callback then
    self.m_callback()
   end
   CCSafeNotificationCenter:postNotification("MsgActivityMapleStoryTreasureUp")
end

function ActivityMapleStoryUpgradeDlg:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function ActivityMapleStoryUpgradeDlg:onTouchMoved(x, y)
    self.touchedInView = false
end

function ActivityMapleStoryUpgradeDlg:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_sprBg, x, y) then 
        self:onCloseButtonClick()
    end
end

return ActivityMapleStoryUpgradeDlg

