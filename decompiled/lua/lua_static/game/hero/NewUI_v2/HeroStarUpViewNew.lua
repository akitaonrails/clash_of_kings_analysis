--英雄星级技能树状 升星面板
local HeroStarUpViewNew = class("HeroStarUpViewNew", PopupBaseView)
local HeroStarSkillTreeCtl = require("game.hero.NewUI_v2.HeroStarSkillTreeCtl"):getInstance()
function HeroStarUpViewNew:ctor( heroId,skillInfo,isUnlockIconCanTouch)
	-- body
    self.skillInfo = skillInfo
	self.heroId = heroId
	self.skillCanUnlock = true
	
	self.m_skillCondition = true 
    self.m_heroCondition = true
	if skillInfo then
		self.m_skillCondition = HeroStarSkillTreeCtl:isSkillCanUnlock(heroId,skillInfo.id)
		self.m_heroCondition =  HeroManager.isTalentSatisfiedAwakenLevel(skillInfo.id,heroId)

		self.condition_awaken_level =  tonumber(CCCommonUtilsForLua:getPropByIdGroup("general_skill", skillInfo.id, "condition_awaken_level")) or 0 
	end
	self.skillCanUnlock = self.m_skillCondition and self.m_heroCondition
    self.isUnlockIconCanTouch = not self.skillCanUnlock and isUnlockIconCanTouch 
	self.cells = {}
	registerTouchHandler(self)
end

function HeroStarUpViewNew:create( heroId,skillInfo,isUnlockIconCanTouch)
	CCLoadSprite:call("doResourceByCommonIndex", 4, true)
    CCLoadSprite:call("doResourceByCommonIndex", 5, true)
    CCLoadSprite:call("doResourceByCommonIndex", 105, true)
	
	CCLoadSprite:call("loadDynamicResourceByName", "newHero")
	CCLoadSprite:call("loadDynamicResourceByName", "science")
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
	local view = HeroStarUpViewNew.new(heroId,skillInfo,isUnlockIconCanTouch)
    utils.getExtendClass( "Template_ui" ):create(view,"HeroStarUpViewNew.ccbi",0,nil,true,
        {"onStarUpButtonClick"})
		
    if view:initView() then
        return view
    end
end

function HeroStarUpViewNew:initView(  )
	self:createSkillDesScrollView()
	local title = self.skillInfo and self.skillInfo:getName() or getLang("169833")
	self.ui.m_titleName:setString(title)
    -- 169834    升星可以解锁新的专有技能
    self.ui.m_detailLabel:setString(getLang("169834"))
    self:refreshView()
    return true
end

function HeroStarUpViewNew:createSkillDesScrollView()
	local bgSize = self.ui.m_scrollParent:getContentSize()

    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(bgSize)
    scrollView:setContentSize(bgSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_scrollParent:addChild(scrollView)
    self.m_desScrollView = scrollView
end

function HeroStarUpViewNew:refreshSkillDesScrollView(linkText)
	self.m_desScrollView:addChild(linkText)
	local bgSize = self.ui.m_scrollParent:getContentSize()
    local lbSize = linkText:getContentSize()
    local height = lbSize.height
    self.m_desScrollView:setContentSize(cc.size(bgSize.width, height))
    bgSize = self.m_desScrollView:getContentSize()
    linkText:setAnchorPoint(cc.p(0,1))
    linkText:setPosition(cc.p(bgSize.width/2 - lbSize.width/2, bgSize.height))
    self.m_desScrollView:setContentOffset(self.m_desScrollView:minContainerOffset())
end

function HeroStarUpViewNew:setSkillDesScrollViewWider(isWider)
	local size = self.ui.m_desBg:getContentSize()
	local bgSize = self.ui.m_scrollParent:getContentSize()
	if isWider then
		self.ui.m_desBg:setContentSize(cc.size(size.width, 230))
		self.ui.m_scrollParent:setContentSize(cc.size(bgSize.width, 185))
		self.m_desScrollView:setViewSize(cc.size(bgSize.width, 185))
	else
		self.ui.m_desBg:setContentSize(cc.size(size.width, 160))
		self.ui.m_scrollParent:setContentSize(cc.size(bgSize.width, 120))
		self.m_desScrollView:setViewSize(cc.size(bgSize.width, 120))
	end
end


function HeroStarUpViewNew:getLinkTextStr( dialog, value, size, colorDialog, colorValue )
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


function HeroStarUpViewNew:setSkillIcon( pNode,skillId,iconName,size)
         

	local frameName = CCCommonUtilsForLua:getPropById(skillId,"frame")
	if not string.isNilOrEmpty(frameName) then
        local frame = frameName ..".png"
        local frameSpr = CCLoadSprite:createSprite(frame)
        pNode:addChild(frameSpr)
    end

	local sprite = CCLoadSprite:call("createSprite", iconName)
	CCCommonUtilsForLua:call("setSpriteMaxSize", sprite, size, true)
	pNode:addChild(sprite)

	
end 

function HeroStarUpViewNew:refreshView(  )
    self.cells = {}
	self.ui.m_starMountNode:removeAllChildren()
	local heroInfo = HeroManager.getHeroInfoById(self.heroId)
	self.ui.m_maxLabel:setString("")
	self.ui.m_nextLabel:setString("")
	self.ui.m_btnNode:setVisible(false)
	self.ui.m_nodeUnlock:setVisible(false)
	self.ui.m_starUpButton:setEnabled(true)

	local nowStar = heroInfo:getCurStar()
	local maxStar = heroInfo:getMaxStar()
	self.ui.m_starMountNode:removeAllChildren()
	local StarCell = myRequire("game.hero.NewUI.HeroStarCell")
	local skillStar =  self.skillInfo and  self.skillInfo:getObtainStarOfHero() - 1
	local totalW = (maxStar - 1) * 60
	for i=1,maxStar do
		local cell = StarCell.create(self.heroId, i,skillStar)
		cell:setPositionX(-totalW * 0.5 + (i - 1) * 60)
		cell:useNewStar()
		self.ui.m_starMountNode:addChild(cell)
		self.cells[#self.cells + 1] = cell
	end

	self:setSkillDesScrollViewWider(not self.skillCanUnlock)

	if nowStar >= maxStar then
		-- 已经达到最大星级
		-- 169842    已达最大星级
		self.ui.m_maxLabel:setString(getLang("169842"))
		self.ui.m_skillNode:setVisible(false)
	else
		-- 还没到最大星级
		-- 169835    解锁技能：
		self.ui.m_nextLabel:setString(getLang("169835"))
		self.ui.m_skillNode:setVisible(true)
        if not self.skillInfo then
			self.ui.m_skillNode:setVisible(false)
		else
			self.ui.m_skillNode:setVisible(true)
			local skillInfo = self.skillInfo
			local iconStr = skillInfo:getIconStr()
			self.ui.m_picNode:removeAllChildren()
			self:setSkillIcon(self.ui.m_picNode,skillInfo.id,iconStr,100)
			--self.ui.m_picNode:addChild(sprite)
			local maxLevel = skillInfo:getMaxLevel()
			local tail = skillInfo:getTail()
			local maxValue =   getLang("683891",skillInfo:getValueByLevel(maxLevel)..tail) 
			self.m_desScrollView:removeChildByName('rich_content')

			local str1 =  skillInfo:getPreDescription()
			local str2 =  skillInfo:getAddDescriptionByLevel(1)
			local linkText = self:getLinkTextStr(str1,str2, 18, 'D5BE7FFF', '00FF00FF')
			if linkText then
				linkText = linkText.."<c 00ff00ff>\n"..maxValue
				local bgSize = self.ui.m_scrollParent:getContentSize()
				local label1 = IFHyperlinkText:call("create", linkText, cc.size(bgSize.width,0))
				label1:setName('rich_content')
				self:refreshSkillDesScrollView(label1)
			end
            self.ui.m_lvLabel:setString("1")
		end
        if not self.skillCanUnlock  then
           	self:setUnlockUI()
        	return
        end

		self.ui.m_btnNode:setVisible(true)

		-- 169833    升星
		self.ui.m_btnStarLabel:setString(getLang("169833"))
		local itemId, num = heroInfo:getNextStarCostIdAndNum()
		local itemIconStr = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "icon") .. ".png"
		local frame = CCLoadSprite:call("loadResource", itemIconStr, CCLoadSpriteType.CCLoadSpriteType_GOODS)
		self.ui.m_btnIcon:setDisplayFrame(frame)
		CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_btnIcon, 45, true)
		
		self.ui.m_needCountLbl:setString(" / "..num)
		local use = getToolCount(itemId)
		self.ui.m_curNumLbl:setString(use)
		self.ui.m_curNumLbl:setColor(use >= num and cc.c3b(255, 255, 255) or cc.c3b(239, 12, 0))
		self.ui.m_needCountLbl:setPositionX(self.ui.m_curNumLbl:getPositionX() + self.ui.m_curNumLbl:getContentSize().width)
	end
end
function HeroStarUpViewNew:setUnlockUI( ... )
	-- body
	self.ui.m_lb1:setString(getLang("118007"))
--	self.ui.m_lb2:setString(getLang("118007"))
	 self.ui.m_lb2:setVisible(false)
    if not self.m_heroCondition then
           
		  local str = getLang("683487")
		  if  self.condition_awaken_level == 1  then
			str = getLang("683488")
		  elseif self.condition_awaken_level == 2 then
			str = getLang("683489")
		  end 
		  self.ui.m_lb2:setString(str)
		  self.ui.m_lb2:setVisible(true)
	else
		 self.ui.m_lb1:setPositionY(62)
		 self.ui.m_nodeUnlockIcon:setPositionY(-12)
	end 
   
    self.ui.m_nodeUnlock:setVisible(true)
	local callBack
	if self.isUnlockIconCanTouch then
		callBack =  function(skillId)
			self:call("closeSelf")
			--打开星级技能树界面
			local view = myRequire("game.hero.NewUI_v2.HeroSkillView").create(self.heroId)
			PopupViewController:call("addPopupInView", view)
			view:jumpToStarTreeNode(skillId)
	    end
	end
    HeroStarSkillTreeCtl:setConditionIcon(self.ui.m_nodeUnlockIcon,self.heroId,self.skillInfo.id,callBack,self.m_skillCondition)
end
function HeroStarUpViewNew:onUpStarEnd( ref )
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
		 LuaController:flyHint("", "", getLang("683892"))--683892=恭喜您，升星成功！
		 self:call("closeSelf")
	 end
	 local sequence = cc.Sequence:create(cc.DelayTime:create(1), cc.CallFunc:create(fun1))
	 self:runAction(sequence)
end
function HeroStarUpViewNew:onStarUpButtonClick(  )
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
	local cnt = getToolCount(itemId)
	if cnt < num then
		local param = {
			heroId = self.heroId,
			needNum = num,
		}
		local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId, param)
		if view then
	  	    PopupViewController:call("addPopupView", view)
		else
			LuaController:flyHint("", "", getLang("102198"))--102198=道具不足
		end
	else
		self.ui.m_starUpButton:setEnabled(false)
		HeroManager.startUpStar(self.heroId)
	end
end
function HeroStarUpViewNew:onEnter(  )
	registerScriptObserver(self, self.onUpStarEnd, "hero_info_back_upstar")
end

function HeroStarUpViewNew:onExit(  )
	unregisterScriptObserver(self, "hero_info_back_upstar")
end


function HeroStarUpViewNew:onTouchBegan(x, y)
    if not touchInside(self.ui.m_nodeBg, x, y) then
       return true
	end

    return false
end
function HeroStarUpViewNew:onTouchEnded(x, y)
    if  not touchInside(self.ui.m_nodeBg, x, y) then
        self:call("closeSelf")
	end
end

return HeroStarUpViewNew
