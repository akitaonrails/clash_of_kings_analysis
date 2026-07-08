local DragonSkillLevelPopupView = class("DragonSkillLevelPopupView", function() return PopupBaseView:call("create") end)
DragonSkillLevelPopupView.__index = DragonSkillLevelPopupView


function DragonSkillLevelPopupView:create()
	local ret = DragonSkillLevelPopupView.new()
    Drequire("game.NewDragon.DragonSkillLevelPopupView_ui"):create(ret, 1)
    if ret:initView() == false then
        return nil
    end
    return ret
end

function DragonSkillLevelPopupView:initView(  )
    self.m_selectVec = {
        golden = false,
        orange = false,
        purple = false,
        blue = false,
        green = false,
    }
    self.ui.m_selectSprite1:setVisible(false)
    self.ui.m_selectSprite2:setVisible(false)
    self.ui.m_selectSprite3:setVisible(false)
    self.ui.m_selectSprite4:setVisible(false)
    self.ui.m_selectSprite5:setVisible(false)
    self.ui.m_allSprite:setVisible(false)
    self.m_allSelected = false
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
    self:setIsHDPanel(true)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
end

function DragonSkillLevelPopupView:refreshView()
    
end

function DragonSkillLevelPopupView:onOkButtonClick(  )
    local dict = CCDictionary:create()
    dict:setObject(CCBool:create(self.m_selectVec.golden), "golden")
    dict:setObject(CCBool:create(self.m_selectVec.orange), "orange")
    dict:setObject(CCBool:create(self.m_selectVec.purple), "purple")
    dict:setObject(CCBool:create(self.m_selectVec.blue), "blue")
    dict:setObject(CCBool:create(self.m_selectVec.green), "green")
    CCSafeNotificationCenter:postNotification("Dragon_SkillLvUp", dict)
    PopupViewController:call("removePopupView", self)
end

function DragonSkillLevelPopupView:onEnter(  )
    self:refreshView()
end


function DragonSkillLevelPopupView:onExit(  )

end

function DragonSkillLevelPopupView:onColButton1Click(  )
    if self.ui.m_selectSprite1:isVisible() then 
        self.ui.m_selectSprite1:setVisible(false)
        self.m_selectVec.golden = false
    else
        self.ui.m_selectSprite1:setVisible(true)
        self.m_selectVec.golden = true
    end
end

function DragonSkillLevelPopupView:onColButton2Click(  )
    if self.ui.m_selectSprite2:isVisible() then 
        self.ui.m_selectSprite2:setVisible(false)
        self.m_selectVec.orange = false
    else
        self.ui.m_selectSprite2:setVisible(true)
        self.m_selectVec.orange = true
    end
end

function DragonSkillLevelPopupView:onColButton3Click(  )
    if self.ui.m_selectSprite3:isVisible() then 
        self.ui.m_selectSprite3:setVisible(false)
        self.m_selectVec.purple = false
    else
        self.ui.m_selectSprite3:setVisible(true)
        self.m_selectVec.purple = true
    end
end

function DragonSkillLevelPopupView:onColButton4Click(  )
    if self.ui.m_selectSprite4:isVisible() then 
        self.ui.m_selectSprite4:setVisible(false)
        self.m_selectVec.blue = false
    else
        self.ui.m_selectSprite4:setVisible(true)
        self.m_selectVec.blue = true
    end
end

function DragonSkillLevelPopupView:onColButton5Click(  )
    if self.ui.m_selectSprite5:isVisible() then 
        self.ui.m_selectSprite5:setVisible(false)
        self.m_selectVec.green = false
    else
        self.ui.m_selectSprite5:setVisible(true)
        self.m_selectVec.green = true
    end
end


function DragonSkillLevelPopupView:onAllButtonClick(  )
   if self.m_allSelected then
        self.m_allSelected = false
        self.m_selectVec.golden = false
        self.m_selectVec.orange = false
        self.m_selectVec.purple = false
        self.m_selectVec.blue = false
        self.m_selectVec.green = false
        self.ui.m_selectSprite1:setVisible(false)
        self.ui.m_selectSprite2:setVisible(false)
        self.ui.m_selectSprite3:setVisible(false)
        self.ui.m_selectSprite4:setVisible(false)
        self.ui.m_selectSprite5:setVisible(false)
        self.ui.m_allSprite:setVisible(false)
    else
        self.m_allSelected = true
        self.m_selectVec.golden = true
        self.m_selectVec.orange = true
        self.m_selectVec.purple = true
        self.m_selectVec.blue = true
        self.m_selectVec.green = true
        self.ui.m_selectSprite1:setVisible(true)
        self.ui.m_selectSprite2:setVisible(true)
        self.ui.m_selectSprite3:setVisible(true)
        self.ui.m_selectSprite4:setVisible(true)
        self.ui.m_selectSprite5:setVisible(true)
        self.ui.m_allSprite:setVisible(true)
    end
end

function DragonSkillLevelPopupView:onTouchBegan( x, y )
	return true
end

function DragonSkillLevelPopupView:onTouchMoved(x, y)

end

function DragonSkillLevelPopupView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode, x ,y) then 
        PopupViewController:call("removePopupView", self)
    end

end


return DragonSkillLevelPopupView
