

local  Design_Dimensions_Width = 640
local  Design_Dimensions_Height = 1136


local  Design_Layer_Width = 2730
local  Design_Layer_Height = 1970

local Utils = Drequire('game.formationTrain.utils.Utils')
local ThemeGuideCtl = require("game.ThemeGuide.ThemeGuideCtl").getInstance()
local ThemeGuideMinMap = class("ThemeGuideMinMap", function( )
	  return PopupBaseView:create()
end)

function ThemeGuideMinMap:create(param,mainConfigId)


	local view = ThemeGuideMinMap.new()
  
	
	if view:initNode(param,mainConfigId) then return view end
end
function  ThemeGuideMinMap:ctor(viewSize)
	Drequire("game.ThemeGuide.ThemeGuideMinMap_ui"):create(self,2,viewSize)
end
function ThemeGuideMinMap:initNode(param,mainConfigId) 
    
    self.posXY = param
    
	local subConfigs = ThemeGuideCtl:getSubConfigByMain(mainConfigId)
	for k,v in pairs(subConfigs) do --这里初始化迷雾  根

		local  spriteNode =  self.ui["m_pSprite"..v.position]
		if spriteNode  then
            
			local state,time = ThemeGuideCtl:getConfigState(v) 

			if condition then
				-- body
			end
			local frame = nil 
			if v.type ==   ThemeGuideCtl.ICON_TYPE.zhuxian  then
				-- body
				--frame = CCLoadSprite:call("getSF", "yatelandisi_xiaoditu_guanqia2.png")
			--else v.type ==   ThemeGuideCtl.ICON_TYPE.zhixian  then
			else
                frame = CCLoadSprite:call("getSF", "yatelandisi_xiaoditu_guanqia3.png")
			end

			if frame then
				-- body
				spriteNode:setSpriteFrame(frame)
			end

			if state == 0 then --按钮变灰色
				CCCommonUtilsForLua:call("setSpriteGray", spriteNode, true)
			elseif  state == 1  then 
			    CCCommonUtilsForLua:call("setSpriteGray", spriteNode, false)
			else 
				CCCommonUtilsForLua:call("setSpriteGray", spriteNode, false)
			end

		end
	end

	--dump(self.posXY,"self.posXY")
	self:initBaseData()
	self:setRectViewPos()
--	self.ui.m_lb1:setString(getLang("684116"))
    self:registerTouch()

	--self:call("setModelLayerDisplay", false)
    return true
end


function ThemeGuideMinMap:setRectViewPos()
	-- body
    
	-- Dprint("posXYx = ",self.posXY.x)
	-- Dprint("posXYy = ",self.posXY.y)

	local  posx =  self.posXY.x *  self.m_MinMapData.width 
	local  posy =  self.posXY.y *  self.m_MinMapData.height 
     

     local  isSide, posx1,posy1 = self:getSpriteMovePos(posx,posy)
	
	
     self.ui.m_pSpriteRect:setPositionX(posx1)
     self.ui.m_pSpriteRect:setPositionY(posy1)
end


function ThemeGuideMinMap:initBaseData()
	-- body
	self.isTouchRect = false

	self.touchRect_x  = 0
    self.touchRect_y  = 0
    
	self.touchMove_x = 0 
	self.touchMove_y = 0 

	self.m_MinMapData = {} 
	self.m_MinMapData.width = self.ui.m_pSpriteMap:getContentSize().width
	self.m_MinMapData.height = self.ui.m_pSpriteMap:getContentSize().height 
	self.m_MinMapData.x = self.ui.m_pSpriteMap:getPositionX()
	self.m_MinMapData.y = self.ui.m_pSpriteMap:getPositionY()
    
	local WinSize = cc.Director:getInstance():getIFWinSize()
	local scalex = WinSize.width/Design_Layer_Width
	local scaley = WinSize.height/Design_Layer_Height
	self.rectWidth =   self.ui.m_pSpriteRect:getContentSize().width * scalex
	self.rectHeight =   self.ui.m_pSpriteRect:getContentSize().height * scaley
    
	
	self.ui.m_pSpriteRect:setContentSize(cc.size(self.rectWidth,self.rectHeight))

	-- local rect1Size =  self.ui.m_pSpriteRect1:getContentSize()

	-- local saclex = self.rectWidth/rect1Size.width
	-- local sacley = self.rectHeight/rect1Size.height
	-- self.ui.m_pSpriteRect1:setScaleX(saclex)
	-- self.ui.m_pSpriteRect1:setScaleY(sacley)
	
	self.ui.m_pSpriteRectScale:setContentSize(cc.size(self.rectWidth,self.rectHeight))
	self.ui.m_pSpriteRectScale:setPosition(ccp(self.rectWidth/2,self.rectHeight/2))
    self.m_MoveRect = {} 
	self.m_MoveRect.left = 0
	self.m_MoveRect.right = self.m_MinMapData.width - self.rectWidth
	self.m_MoveRect.top = self.m_MinMapData.height - self.rectHeight
	self.m_MoveRect.bottom = 0
	
end

function ThemeGuideMinMap:registerTouch(  )
	local touchLayer = cc.Layer:create()
    function onTouch(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:addChild(touchLayer)
    touchLayer:setTouchEnabled(true)
    touchLayer:registerScriptTouchHandler(onTouch)
    touchLayer:setSwallowsTouches(false)
    self._touchLayer = touchLayer

	
	--dump(self.m_insideRect,"self.m_insideRect")
end
function ThemeGuideMinMap:onTouchBegan( x,y )


	if touchInside(self.ui.m_pSpriteRect,x,y) then
		-- body
		self.isTouchRect = true
        self.touchRect_x = x 
	    self.touchRect_y = y
	end

    self.touchMove_x = x
	self.touchMove_y = y
	
    return true
end

function ThemeGuideMinMap:onTouchMoved( x,y )
    
	 self:setSpriteRectMove(x,y)

end 



function ThemeGuideMinMap:setSpriteRectMove(x,y)
	-- body
	if self.isTouchRect then
		-- body
		local dx = self.touchRect_x - x 
		local dy =  self.touchRect_y - y 

		local disx = self.ui.m_pSpriteRect:getPositionX() - dx 
		local disy = self.ui.m_pSpriteRect:getPositionY() - dy
		
         
		local  isSide, posx,posy = self:getSpriteMovePos(disx,disy)
        
		if isSide then
			-- body
			self.ui.m_pSpriteRect:setPositionX(posx)
		    self.ui.m_pSpriteRect:setPositionY(posy)

		    self.touchRect_x = x 
		    self.touchRect_y = y 
		else 
			self.isTouchRect = false 
			self.touchRect_x  = 0
			self.touchRect_y = 0
		end
		
	end

end


function ThemeGuideMinMap:getSpriteMovePos(x,y)
	
	  x  =  math.min(self.m_MoveRect.right, math.max(x, self.m_MoveRect.left)) 
	  y  =  math.min(self.m_MoveRect.top, math.max(y, self.m_MoveRect.bottom))    

	--   if   x  > self.m_MoveRect.left and x < self.m_MoveRect.right 
	--        and y > self.m_MoveRect.bottom and y < self.m_MoveRect.top then
	-- 	-- body
	 return true,x,y 
end

function ThemeGuideMinMap:onTouchEnded( x,y )
   
	if self.isTouchRect then
		-- body
		self.isTouchRect = false 
		self.touchRect_x  = 0
		self.touchRect_y = 0
	end

	if touchInside(self.ui.m_pLayerTouch,x,y) then 
		return 
	end 
 
	local dx =  math.abs(self.touchMove_x - x )  
	local dy =   math.abs(self.touchMove_y - y )
   
	if dx < 10 and dy < 10 then 
		self:onCloseButtonClick()
	end 

	 
end 

function ThemeGuideMinMap:getPosScale() --得到比例
	-- body
    local  rect_x = self.ui.m_pSpriteRect:getPositionX() 
	local  rect_y = self.ui.m_pSpriteRect:getPositionY()  
    
	local  dx = rect_x   +  self.rectWidth/2
	local  dy = rect_y   +  self.rectHeight/2  
     
	return dx/self.m_MinMapData.width, dy/self.m_MinMapData.height
end


function ThemeGuideMinMap:onCloseButtonClick()
	
	 
	local scale_x ,scale_y =  self:getPosScale()
  	local dic = {}
	dic.sx = scale_x
	dic.sy = scale_y
    
    gNotifierCenter:trigger("MSG_PAGEVIEW_MOVE", dic)
	
  --  self:call("closeSelf")
	PopupViewController:call("removePopupView", self)
end 
function ThemeGuideMinMap:onEnter( )
	self:call("setModelLayerDisplay", false)
	-- self:setTitleName(getLang("684131"))
end
function ThemeGuideMinMap:onExit( )
	self:call("setModelLayerDisplay", true)
	--刷新总入口icon小红点
	-- ThemeGuideCtl:getEvent('ThemeGuideCtl_refresh'):emit()
end
return ThemeGuideMinMap
