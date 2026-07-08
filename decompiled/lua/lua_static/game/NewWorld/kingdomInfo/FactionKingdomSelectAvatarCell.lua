-------------------------------------------- FactionKingdomSelectAvatarCell Start --------------------------------------------
local FactionKingdomSelectAvatarCell = class("FactionKingdomSelectAvatarCell", function()
    return cc.Layer:create()
end)

local ccud = cc.UserDefault:getInstance()


function FactionKingdomSelectAvatarCell:create(idx)
    local ret = FactionKingdomSelectAvatarCell.new()
    utils.getExtendClass( "Template_ui" ):create(ret,"FactionKingdomSelectAvatarCell.ccbi", 0, nil,true,nil)
    ret:initView()
    return ret
end

function FactionKingdomSelectAvatarCell:initView()
    -- self:setContentSize(CCSize(140, 260))
   -- self.ui.nodeccb:setPosition(ccp(70, 150))
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    
    self.ui.m_pSpriteRed:setVisible(false)
    
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)

end
function FactionKingdomSelectAvatarCell:onTouchBegan(x, y) 
    
    if (isTouchInside(self.ui.m_pLayerTouch, x, y)) then
		self.m_touchPoint = ccp(x, y)	
		return true
	end

    return false
end 




function FactionKingdomSelectAvatarCell:onTouchEnded(x, y)  
    
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    
    
    if self.setSelectDelegate then
        -- body
        self.setSelectDelegate(self.selectId)
    end
    ccud:setBoolForKey(self.bargain_king_savekey,false)
    self.ui.m_pSpriteRed:setVisible(false)
    self:setSelect(true)
end

function FactionKingdomSelectAvatarCell:refreshCell(info ,idx,isView)
    self.m_info = info
    self.selectId = idx

    self.bargain_king_savekey = "FactionKFlags_"..utils.getSelfUid().."_"..info.id
    self.ui.m_iconNode:removeAllChildren()

    local spr =   utils.getSafeSprite(info.icon..".png", "NewWorld_1.png")
    spr:setScale(0.5)
    self.ui.m_iconNode:addChild(spr)

    self:setSelect(isView)

    CCCommonUtilsForLua:call("setSpriteGray",spr, self.m_info.state == "0")

    
    if  self.m_info.state == "1" then 
        self.ui.m_pSpriteRed:setVisible(self:isViewRed())
        
        if isView then 
            self.ui.m_pSpriteRed:setVisible(false)
            ccud:setBoolForKey(self.bargain_king_savekey,false)
        end 
    else 
        self.ui.m_pSpriteRed:setVisible(false)
    end 
    self.ui.m_pLabelActivate:setString(getLang("52145739"))
    self.ui.m_pLabelActivate:setVisible(self.m_info.isUse == "1")
    
    
end

function FactionKingdomSelectAvatarCell:isViewRed()

    local isView = ccud:getBoolForKey(self.bargain_king_savekey,true)

    return  isView
end 


function FactionKingdomSelectAvatarCell:getCellInfo()
    return self.m_info
end

function FactionKingdomSelectAvatarCell:resetSelectSign()
    self.ui.m_selectSign:setVisible(self.m_info.beSelect)
end

function FactionKingdomSelectAvatarCell:setSelect(select)
      self.ui.m_selectSign:setVisible(select)
  
end

function FactionKingdomSelectAvatarCell:onCleanup()

    if  self.m_info.state == "1" then  
        ccud:setBoolForKey(self.bargain_king_savekey,false)
    end 
   
end 

function FactionKingdomSelectAvatarCell:setSelectFun(setSelect)
    -- body
    self.setSelectDelegate = setSelect
    -- self.ui.m_pSpriteSelect:setVisible(true)
end
-------------------------------------------- FactionKingdomSelectAvatarCell End --------------------------------------------

return FactionKingdomSelectAvatarCell