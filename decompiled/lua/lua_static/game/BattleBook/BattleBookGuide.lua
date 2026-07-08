--战技书 引导界面
local  BattleBookCtl = require("game.BattleBook.BattleBookCtl").getInstance()
local HUAFU_DIS = 400
local BattleBookGuide = class("BattleBookGuide", function( )
	  return PopupBaseView:create()
end)

function  BattleBookGuide:ctor()
    
end

function BattleBookGuide:create(data)
	local view = BattleBookGuide.new()
	CCLoadSprite:call("loadDynamicResourceByName", "BattleBookGuide")
	Drequire("game.BattleBook.BattleBookGuide_ui"):create(view, 0)
	if view:initNode(data) then return view end
end

function BattleBookGuide:initNode(data ) 
	local para = data:valueForKey("para"):getCString()
	local paraList = string.split(para, "|")
	local type = atoi(paraList[1]) or 1
	
    self.ui["m_node"..type]:setVisible(true)
	self["guide"..type](self,paraList[2])
	return true
end
function BattleBookGuide:guide1()
	tolua.cast(self.ui.m_nodeClip, "cc.ClippingRectangleNode")
	self.ui.m_sprTa:setVisible(true)
	--塔图片移动
	local size = self.ui.m_nodeClip:getContentSize()
	local sprSize = self.ui.m_sprTa:getContentSize()
	local action = cc.MoveTo:create(3,ccp(320,size.height - sprSize.height +100))
	local callFunc = cc.CallFunc:create(function ()
		--下一步
		self:closeSelf()
	end)
	self.ui.m_sprTa:runAction(cc.Sequence:create(action,callFunc))
end
function BattleBookGuide:guide2()
	--画幅
	self.startPos =  ccp(self.ui.m_sprArrow:getPosition())
	tolua.cast(self.ui.m_haufuClip, "cc.ClippingRectangleNode")
	self:registerTouch()
    
end
function BattleBookGuide:guide3(para)
	self.heroBGSpine = BattleBookCtl:addSpine("guideHero","beiban",self.ui.m_nodeBgSpine)
	self.heroGuangSpine = BattleBookCtl:addSpine("guideHero","mingpai",self.ui.m_node3)
	self.guideIds = string.split(para,",")
	self.curTag = 1
	self.heroIds =  BattleBookCtl:getConfig():getGuideHeroConfig()
	self.heroIds={"53160005","53160006"}
	for i=1,2 do
		self.ui["m_nodeHero"..i]:removeAllChildren()
        local heroId = self.heroIds[i]
		local spriteHero = HeroManager.createHeroBody(heroId)
		self.ui["m_nodeHero"..i]:addChild(spriteHero)
		local heroInfo = HeroManager.getHeroInfoById(heroId)
	    self.ui["m_lbName"..i]:setString(getLang(heroInfo.name))
	end
	
	self:refreshHeroSelect()
end
function BattleBookGuide:refreshHeroSelect()
	local armyPicName = {{"zhanjishuguide07.png","zhanjishuguide04.png"},
	{"zhanjishuguide08.png","zhanjishuguide03.png"}}
	for i=1,2 do
		local isSelect = self.curTag == i
		local bgName = isSelect and "zhanjishuguide06.png" or "zhanjishuguide05.png"
		self.ui["m_sprBg"..i]:setSpriteFrame(CCLoadSprite:call("getSF", bgName))
		local titlePic = isSelect and "zhanjishuguide01.png" or "zhanjishuguide02.png"
		self.ui["m_sprTitle"..i]:setSpriteFrame(CCLoadSprite:call("getSF", titlePic))
		
		local armyPic = armyPicName[i][isSelect and 1 or 2 ]
		self.ui["m_sprArmy"..i]:setSpriteFrame(CCLoadSprite:call("getSF", armyPic))
		self.ui["m_sprSelect"..i]:setVisible( self.curTag == i)
	end
	
	if self.heroBGSpine then
		local posX = {160,480}
	   self.heroBGSpine:setPositionX(posX[self.curTag])
	end
	if self.heroGuangSpine then
		local pos = {ccp(42,-108),ccp(362,-108)}
	   self.heroGuangSpine:setPosition(pos[self.curTag])
	end
end
function BattleBookGuide:onClickSelectHero(pSender, event)
	local tag = pSender:getTag()
	if self.curTag == tag then
		return
	end
	self.curTag = tag
	self:refreshHeroSelect()
end
function BattleBookGuide:onClickBtnOK()
	if  not self.guideIds[self.curTag] ~= "" then
        BattleBookCtl:reqSelectHero(self.heroIds[self.curTag])
		self:closeSelf()
	end
end
function BattleBookGuide:registerTouch(  )
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		elseif  eventType == "ended" then
            self:onTouchEnded(x, y)
		end 
		
     end
     self.ui.m_touchLayer:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
     self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
     self.ui.m_touchLayer:setTouchEnabled(true)
     self.ui.m_touchLayer:setSwallowsTouches(true)
end

function BattleBookGuide:onTouchBegan( x,y )
    if touchInside( self.ui.m_node2, x, y) then
		self.isSuccess = false
		self.touchBegin = ccp(x,y)
		return true
	end
    return false
end
function BattleBookGuide:onTouchMoved(x, y)
	if type(x) == "table" then return end
	local arrowX = self.ui.m_sprArrow:getPositionX()
	if arrowX - self.startPos.x >=  HUAFU_DIS then
		--结束解锁成功
		self.isSuccess = true
		self:huafuSucess()
	else
		local moveX = x - self.touchBegin.x
		local realX = self.startPos.x + moveX
		realX = math.max(self.startPos.x ,realX)
        self.ui.m_sprArrow:setPositionX(realX)
		
		local percent =  (realX - self.startPos.x) / HUAFU_DIS
		local rect = self.ui.m_haufuClip:getClippingRegion()
		rect.width = HUAFU_DIS * percent
		self.ui.m_haufuClip:setClippingRegion(rect)  
		
	end
end
function BattleBookGuide:onTouchEnded(x,y)
    if self.isSuccess then
		return
	end
    --没成功 退回
	local arrowX =  self.ui.m_sprArrow:getPositionX()
	
    self.ui.m_touchLayer:setTouchEnabled(false)
	local SPEED = 1000
	local allTime = (arrowX - self.startPos.x)/SPEED
	local startW = self.ui.m_haufuClip:getClippingRegion().width
	local endW = 0
	local actionClip =   cc.ActionFloat:create(allTime,startW,endW,function ( width )
		local rect = self.ui.m_haufuClip:getClippingRegion()
		rect.width = width
		self.ui.m_haufuClip:setClippingRegion(rect)  
	 end)
	local action = cc.MoveTo:create(allTime,self.startPos)
	local spawn = cc.Spawn:create(actionClip,action)
	local callFunc = cc.CallFunc:create(function()
		self.ui.m_touchLayer:setTouchEnabled(true)
	end)
	self.ui.m_sprArrow:stopAllActions()
	self.ui.m_sprArrow:runAction( cc.Sequence:create(spawn,callFunc))
end
function BattleBookGuide:huafuSucess()
	self.ui.m_touchLayer:setTouchEnabled(false)
	BattleBookCtl:addSpine("guideHuaFu","animation",self.ui.m_nodeFuSpine)
	local function playEnd()
		--打开战技书界面
	   self:closeSelf()
	   BattleBookCtl:showPopView()
	end
		--延时弹出倒计时
	runTimeDelayFunc(self, playEnd, 2)
	self.ui.m_sprArrow:setVisible(false)
end
function BattleBookGuide:onEnter( )
	CCCommonUtilsForLua:call("setHardExitEnabled", false)
end
function BattleBookGuide:onExit( )
	CCCommonUtilsForLua:call("setHardExitEnabled", true)
end
return BattleBookGuide
