BattleBookSelectConfirm = class("BattleBookSelectConfirm", function()
        return PopupBaseView:create()
    end
)
BattleBookSelectConfirm.__index = BattleBookSelectConfirm
------------------------------------------ ToolNumSelectView Start --------------------------------------------


local BattleBookCtl = require("game.BattleBook.BattleBookCtl").getInstance()
local BattleBookConst = require("game.BattleBook.BattleBookConst")
function BattleBookSelectConfirm:create(params,callback)
	local view = BattleBookSelectConfirm.new()
	if view:initView(params,callback) == false then
		return nil
	end
  	return view
end


function BattleBookSelectConfirm:checkBookState(bookUuid)

      local bookInfo = BattleBookCtl:getBookInfoByUuid(bookUuid)
       
      if bookInfo.onType == BattleBookConst.WEARTYPE.NOT then
          return  false 
      end 
 
      if  bookInfo.onType == BattleBookConst.WEARTYPE.HERO then 
          return true 
	  elseif bookInfo.onType == BattleBookConst.WEARTYPE.ZHENFA then 
           return   bookInfo.state == "1"   or   bookInfo.state == "2"
      else 
		   return false
      end 
end 

function BattleBookSelectConfirm:setTagBookIcon(node)
     local onType = self.params.tagType
     local bg_spr = CCLoadSprite:call("createSprite","icon_bg01.png")
     node:addChild(bg_spr)
     local scale = 1
     if onType ==  BattleBookConst.WEARTYPE_ORIGIN.HERO then
            --英雄头像
            local heroInfo = HeroManager.getHeroInfoById(self.params.heroId)
            if not heroInfo  then
                return
            end
            wearName = HeroManager.getHeroHeadPicName(heroInfo.id)
            scale = 0.65

    elseif onType ==  BattleBookConst.WEARTYPE_ORIGIN.MARCH  then
		wearName = "icon_chuzhan00.png"
    elseif onType ==  BattleBookConst.WEARTYPE_ORIGIN.DEF_CITY  then
		wearName = "icon_shoucheng00.png"
		 scale = 0.65
    end

    local spr = CCLoadSprite:call("createSprite",wearName)
    spr:setScale(scale)
    node:addChild(spr)
end 

function BattleBookSelectConfirm:setBookIcon()

	self.m_pNodeTow:setVisible(false)
	self.m_pNodeOne:setVisible(false)
    
	if self.tagUuid == "" then  --取消
		self.m_pNodeOne:setVisible(true)
	elseif self.params.defUuid == "" and self.params.tagUuid ~= "" then  --直接上
		
		

		if  self:checkBookState(self.params.tagUuid)  then 
			self.m_pNodeTow:setVisible(true)
			BattleBookCtl:setBookIcon(self.params.tagUuid,self.m_pNodeDef)
			self:setTagBookIcon(self.m_pNodeTag)
		else 
			self.m_pNodeOne:setVisible(true)
			self:setTagBookIcon(self.m_pNodeOne)
		end 
		--BattleBookCtl:setBookIcon(self.tagUuid,self.m_pNodeOne)
	elseif self.params.defUuid ~= "" and self.params.tagUuid ~= "" then  --替换
		self.m_pNodeTow:setVisible(true)
		--self:setTagBookIcon(self.m_pNodeTag)
		BattleBookCtl:setBookIcon(self.params.tagUuid,self.m_pNodeDef)
		BattleBookCtl:setBookIcon(self.params.defUuid,self.m_pNodeTag)
	end 
end 
function BattleBookSelectConfirm:initView(params,callback)
	MyPrint("BattleBookSelectConfirm:initView minNum maxNum",minNum, maxNum)
	if self:init(true, 0) == false then
		-- MyPrint("BattleBookSelectConfirm init error")
    	return false
	end
	self:setHDPanelFlag(true)
	--ccb
	local m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
	local proxy = cc.CCBProxy:create()
	local ccbiURL = ""
	ccbiURL = "ccbi/BattleBookSelectConfirm.ccbi"
  	self.m_bIsPad = m_bIsPad
  	local nodeccb = CCBReaderLoad(ccbiURL,proxy, self)
	if nodeccb == nil then
		-- MyPrint("BattleBookSelectConfirm loadccb error")
		return false
	end
	if m_bIsPad then
		nodeccb:setScale(2.0)
	end
	self:setContentSize(cc.Director:getInstance():getIFWinSize())
  	self:addChild(nodeccb)
	self.ccbNode = nodeccb
	--data
     
	self.m_callback = callback
	self.params = params
	--
    CCCommonUtilsForLua:call("setButtonTitle", self.m_useBtn, getLang("190015"))
	self.m_pLabelTittle:setString(getLang("53109845"))
	
	--event
	local function onNodeEvent(event)
		if event == "enter" then
			self:onEnter()
		elseif event == "exit" then
			self:onExit()
		end
	end
  	self.ccbNode:registerScriptHandler(onNodeEvent)
  	function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
	local touchif = tolua.cast(self,"cc.CCIFTouchNode")
    if touchif ~= nil then
        local dic1 = CCDictionary:create()
        dic1:setObject(CCBool:create(true),"1")
        touchif:comFunc("setTouchEnabled", dic1)
        -- MyPrint("BattleBookSelectConfirm:registerScriptTouchHandler")
        touchif:registerScriptTouchHandler(onTouch)
    end
     
	self.m_pLabelDes:setString(getLang("53109846"))
	self:setBookIcon()
    return true
end




function BattleBookSelectConfirm:onEnter()
	
end

function BattleBookSelectConfirm:onExit()
   
end

function BattleBookSelectConfirm:onTouchBegan(x, y)
	return true
end

function BattleBookSelectConfirm:onTouchMoved(x, y)
end

function BattleBookSelectConfirm:onTouchEnded(x, y)
	if touchInside(self.m_touchNode, x, y) == false then
		-- MyPrint("BattleBookSelectConfirm:onTouchEnded touchInside m_clickArea")
		self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")						
	end
end

function BattleBookSelectConfirm:onClickClose()
	    self = tolua.cast(self, "PopupBaseView")
        self:call("closeSelf")
end 

function BattleBookSelectConfirm:onUseClick()
    
	if self.m_callback then 
		self.m_callback()
		self:onClickClose()
	end 
end 


return BattleBookSelectConfirm