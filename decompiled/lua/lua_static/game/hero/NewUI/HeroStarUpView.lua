local HeroStarUpView = class("HeroStarUpView", function (  )
	return PopupBaseView:call("create")
end)

function HeroStarUpView:ctor( heroId )
	-- body
	self.heroId = heroId
	self.cells = {}
end

function HeroStarUpView.create( heroId )
	-- body
	local ret = HeroStarUpView.new(heroId)
	if ret:initSelf() ~= true then
		ret = nil
	end
	return ret
end

function HeroStarUpView:initSelf(  )
	self:init(true, 0)
    self:setHDPanelFlag(true)

    local heroInfo = HeroManager.getHeroInfoById(self.heroId)
    if nil == heroInfo then
    	return false
    end

    CCLoadSprite:call("doResourceByCommonIndex", 4, true)
    CCLoadSprite:call("doResourceByCommonIndex", 5, true)
    CCLoadSprite:call("doResourceByCommonIndex", 105, true)
	
	CCLoadSprite:call("loadDynamicResourceByName", "newHero")
	CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)

    local winsize = cc.Director:getInstance():getIFWinSize()
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "HeroStarUpView"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    if nil == node then
        MyPrint("nil == node")
        return false
    end
    self:addChild(node)
    self:setContentSize(node:getContentSize())
    MyPrint("node size ")
    dump(node:getContentSize(), "size")
    self.m_scaleBase = 1
     --英雄半身像
    self.img_heroBody:removeAllChildren()
    local v = self.heroId
    local height = cc.Director:getInstance():getIFWinSize().height/self.m_scaleBase - 300
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	height = 852 - 300
    end
    local spriteHero = HeroManager.createHeroBody(v, height, true, true)
    self.img_heroBody:addChild(spriteHero)
    local th = winsize.height
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
    	th = th / 2.4
    end
    self.img_heroBody:setPositionY(self.img_heroBody:getPositionY() + (1136 - th))

    --英雄背景
    self.img_heroBg:removeAllChildren()
    local cf = CCLoadSprite:call("getSF",heroHeadBg)
    local heroHeadBg = string.format("%s.png", CCCommonUtilsForLua:call("getPropByIdGroup","general_base",self.heroId, "bg_pic"))
    if cf == nil then
        MyPrint("hero background sprite is nil")
		heroHeadBg = "BG_yingxiongbeijing_longyi.png"
	end
    local spriteBg = CCLoadSprite:createSprite(heroHeadBg)
    spriteBg:setScale(2)
    spriteBg:setAnchorPoint(cc.p(0.5, 0))
	self.img_heroBg:addChild(spriteBg)
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		self.img_heroBg:setPositionY(self.img_heroBg:getPositionY() + (1136 - th) + 100)
	else
		self.img_heroBg:setPositionY(self.img_heroBg:getPositionY() + (1136 - th))
	end

    -- 169834    升星可以解锁新的专有技能
    self.m_detailLabel:setString(getLang("169834"))

    local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self:registerScriptHandler(onNodeEvent)

  	local add = winsize.height - 852
  	if CCCommonUtilsForLua:call("isIosAndroidPad") then
  		add = winsize.height - 2048
  		add = add / 2.4
  	end
  	self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY() - add)

	return true
end

function HeroStarUpView:onEnter(  )
	-- 169833    升星
	self:call("setTitleName", getLang("169833"))
	-- body
	self:refreshView()

	local function onUpStarEnd(ref)
        local heroInfo = HeroManager.getHeroInfoById(self.heroId)
        if nil == heroInfo then
        	return
        end

        local star = heroInfo:getCurStar()
        if star > #self.cells or star <= 0 then
        	return
        end
        local cell = self.cells[star]
        cell:showUpAni()
        local function fun1(  )
        	self:refreshView()
        end
        local sequence = cc.Sequence:create(cc.DelayTime:create(1), cc.CallFunc:create(fun1))
        self:runAction(sequence)
    end   
    local handler = self:registerHandler(onUpStarEnd)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "hero_info_back_upstar")
end

function HeroStarUpView:onExit(  )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "hero_info_back_upstar")
end

function HeroStarUpView:getLinkTextStr( dialog, value, size, colorDialog, colorValue )
    if not dialog then
        return nil
    end
    local length = string.len(dialog)
    local pos = string.find(dialog, '{0}')
    if not pos then
        local tableContent = {'<s ',size,'><c ',colorDialog,'>',dialog,'<c ',colorValue,'>' , value , '<c ',colorDialog,'>'}
		local str = table.concat(tableContent, '')
		return str
    end
    local tableContent = {'<s ',size,'><c ',colorDialog,'>',string.sub(dialog, 1, pos-1),'<c ',colorValue,'>' , value , '<c ',colorDialog,'>'}
    local str = table.concat(tableContent, '')
    if pos+3 < length then
        str = str..string.sub(dialog, pos+3)
    end
    return str
end

function HeroStarUpView:refreshView(  )
	MyPrint("HeroStarUpView:refreshView")
	self.cells = {}
	self.m_starMountNode:removeAllChildren()
	local heroInfo = HeroManager.getHeroInfoById(self.heroId)
	self.m_maxLabel:setString("")
	self.m_nextLabel:setString("")
	self.m_btnNode:setVisible(false)
	self.m_itemNode:setVisible(false)
	self.m_starUpButton:setEnabled(true)
	if nil == heroInfo then
		return false
	end
	local nowStar = heroInfo:getCurStar()
	local maxStar = heroInfo:getMaxStar()
	MyPrint("nowStar maxStar ", nowStar, maxStar)
	self.m_starMountNode:removeAllChildren()
	local StarCell = myRequire("game.hero.NewUI.HeroStarCell")
	local totalW = (maxStar - 1) * 60
	for i=1,maxStar do
		local cell = StarCell.create(self.heroId, i)
		cell:setPositionX(-totalW * 0.5 + (i - 1) * 60)
		cell:useNewStar()
		self.m_starMountNode:addChild(cell)
		self.cells[#self.cells + 1] = cell
	end

	if nowStar >= maxStar then
		-- 已经达到最大星级
		-- 169842    已达最大星级
		self.m_maxLabel:setString(getLang("169842"))
		self.m_skillNode:setVisible(false)
	else
		-- 还没到最大星级
		-- 169835    解锁技能：
		self.m_nextLabel:setString(getLang("169835"))
		self.m_skillNode:setVisible(true)

		local skillId = heroInfo:getNextStarUnlockSkillId()
		MyPrint("skillId ", skillId)
		if skillId == "" then
			self.m_skillNode:setVisible(false)
		else
			self.m_skillNode:setVisible(true)
			local skillInfo = NewHeroBaseSkillInfo.new(skillId)
			local iconStr = skillInfo:getIconStr()
			local sprite = CCLoadSprite:call("createSprite", iconStr)
			CCCommonUtilsForLua:call("setSpriteMaxSize", sprite, 70, true)
			self.m_picNode:removeAllChildren()
			self.m_picNode:addChild(sprite)
			self.m_nameLabel:setDimensions(0, 0)
			self.m_nameLabel:setString(skillInfo:getPreDescription())
			if self.m_nameLabel:getContentSize().width > 380 then
				self.m_nameLabel:setDimensions(380, 0)
			end

			if skillInfo:getValueByLevel(1) == 0 then --level等于0,无效值，不显示
				self.m_nextNumLabel:setVisible(false)
			end

			self.m_nextNumLabel:setString(skillInfo:getAddDescriptionByLevel(1))
			self.m_nextNumLabel:setPositionX(self.m_nameLabel:getPositionX() + self.m_nameLabel:getContentSize().width + 5)
			self.m_skillNode:removeChildByName('rich_content')
			local linkText = self:getLinkTextStr(self.m_nameLabel:getString(), self.m_nextNumLabel:getString(), 18, 'D5BE7FFF', '00FF00FF')
			if linkText then
				local label1 = IFHyperlinkText:call("create", linkText, cc.size(380,0))
				label1:setAnchorPoint(cc.p(0, 0.5))
				self.m_skillNode:addChild(label1)
				label1:setPosition(self.m_nameLabel:getPosition())
				label1:setName('rich_content')
				self.m_nameLabel:setString('')
				self.m_nextNumLabel:setString('')
			end

			self.m_lvLabel:setString("1")
		end

		self.m_btnNode:setVisible(true)
		-- 169833    升星
		self.m_btnStarLabel:setString(getLang("169833"))
		local itemId, num = heroInfo:getNextStarCostIdAndNum()
		local itemIconStr = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "icon") .. ".png"
		local frame = CCLoadSprite:call("loadResource", itemIconStr, CCLoadSpriteType.CCLoadSpriteType_GOODS)
		self.m_btnIcon:setDisplayFrame(frame)
		CCCommonUtilsForLua:call("setSpriteMaxSize", self.m_btnIcon, 45, true)
		self.m_btnNumLabel:setString(CC_CMDITOA(num))
		self.m_itemNode:setVisible(true)
		local tinfo = ToolController:call("getToolInfoForLua", itemId)
		if nil ~= tinfo then
			self.m_numLabel:setString(CC_CMDITOA(tinfo:call("getCNT")))
		end
		self.m_addBtn:setPositionX(self.m_numLabel:getPositionX() + self.m_numLabel:getContentSize().width + 31)
		self.m_addSpr:setPositionX(self.m_addBtn:getPositionX())
		self.m_iconNode:removeAllChildren()
		local spr = CCLoadSprite:call("createSprite", itemIconStr, CCLoadSpriteType.CCLoadSpriteType_GOODS)
		self.m_iconNode:addChild(spr)
		CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 45, true)

	end

end

function HeroStarUpView:onStarUpButtonClick(  )
	-- body
	local heroInfo = HeroManager.getHeroInfoById(self.heroId)
	if nil == heroInfo then
		return
	end
	local nowStar = heroInfo:getCurStar()
	local maxStar = heroInfo:getMaxStar()
	if nowStar >= maxStar then
		return 
	end
	local itemId, num = heroInfo:getNextStarCostIdAndNum()
	local tinfo = ToolController:call("getToolInfoForLua", itemId)
	if nil == tinfo then
		return
	end
	local cnt = tinfo:call("getCNT")
	if cnt < num then
		local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
		local param = {
			heroId = self.heroId,
			needNum = num,
		}
	  	PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId, param))
	else
		self.m_starUpButton:setEnabled(false)
		HeroManager.startUpStar(self.heroId)
	end
end

function HeroStarUpView:onAddClick(  )
	local heroInfo = HeroManager.getHeroInfoById(self.heroId)
	if nil == heroInfo then
		return
	end
	local itemId, num = heroInfo:getNextStarCostIdAndNum()
	itemId = math.tonumber(itemId)
	local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
	local param = {
		heroId = self.heroId,
		needNum = num,
	}
  	PopupViewController:call("addPopupView", ItemGetMethodView:create(itemId, param))
end

return HeroStarUpView
