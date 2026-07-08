-- 狂欢绘本图片node

local CarnivalPictureBookNode = class("CarnivalPictureBookNode", function()
    return cc.Layer:create()
end)

function CarnivalPictureBookNode:ctor(data)
    utils.getExtendClass( "Template_ui" ):create(self, "CarnivalPictureBookNode.ccbi", 0, nil, true,
    nil)
    self:initNode(data)
end

function CarnivalPictureBookNode:refresh(data)
    self.index = atoi(data.index) + 1
    local nextUnLockPictureTime = tonumber(data.nextUnLockPictureTime) or 0 
    local now = WorldController:call("getInstance"):call("getTime")
    -- self.ui.m_sprLock:setVisible(now < nextUnLockPictureTime)
    self.ui.m_sprLock:setVisible(false)
    self.ui.m_lblTips:setString(getLang(data.tips))
    local allUnLock = true
    local bgPic = string.format("57637_paper_bg_%d.png", self.index)
    self.ui.m_bg1:setSpriteFrame(utils.getSafeSpriteFrame(bgPic, "57637_paper_bg_1.png"))
    for k=1, 5 do
        local strPic = string.format("57637_book_%d.png", k)
        local strPicDefault = string.format("57637_book_%d.png", k)
        self.ui["m_sprGray" .. k]:setSpriteFrame(utils.getSafeSpriteFrame(strPic, strPicDefault))
        
        local isUnlock = now >= nextUnLockPictureTime 
                         and (self.cpbCtl.sectionProcess1 >= self.index 
                             or (self.cpbCtl.sectionProcess1 == self.index - 1 
                                 and self.cpbCtl.sectionProcess2 >= k))
        self.ui["m_sprGray" .. k]:setScaleX(isUnlock and 0 or 1)
        allUnLock = allUnLock and isUnlock
    end
 --   self.ui.m_lblTips:setVisible(allUnLock)
      self.ui.m_lblTips:setVisible(true)
end

function CarnivalPictureBookNode:initNode(data)
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
    self.cpbCtl = require("game.WelfareIntegrate.CarnivalPictureBook.CarnivalPictureBookController"):getInstance()
    self:refresh(data)
end

function CarnivalPictureBookNode:onTouchBegan(x, y)
    self.touchType = nil
    self.m_touchPos = ccp(x, y)
    if touchInside(self.ui.m_bg1, x, y) then
        self.touchType = 1
        self.m_isMove = false
    end
    return true
end

function CarnivalPictureBookNode:onTouchMoved(x, y)
    if isTouchInside(self.ui.m_bg1, x, y) then
		local dis = math.abs(self.m_touchPos.x - x)
		if dis > 10 then
    		self.m_isMove = true
    	end
    end
end

function CarnivalPictureBookNode:onTouchEnded(x, y)
    if self.touchType == 1 and self.m_isMove == false then
        
    end
end

function CarnivalPictureBookNode:updateView()
    local sprIndex = 0 
    if self.index == self.cpbCtl.sectionProcess1+1 then
        sprIndex = self.cpbCtl.sectionProcess2
    elseif (self.index == self.cpbCtl.sectionProcess1 
    and self.cpbCtl.sectionProcess2 == 0) then
        sprIndex = self.cpbCtl.sectionNum
    end
    if sprIndex > 0 then
        local spr = self.ui["m_sprGray" .. sprIndex] 
        if spr then
            spr:stopAllActions()
            local scaleTo = cc.ScaleTo:create(1, 0, 1)
            local callBack = cc.CallFunc:create(function ()
                if sprIndex == 5 then
                    self.ui.m_lblTips:setVisible(true)
                end
            end)
            local seq = cc.Sequence:create(scaleTo, callBack)
            spr:runAction(seq)
        end
    end
end

function CarnivalPictureBookNode:onEnter()
    registerScriptObserver(self, self.updateView, "CarnivalPictureBook:showAni")
end

function CarnivalPictureBookNode:onExit()
    unregisterScriptObserver(self, "CarnivalPictureBook:showAni")
end

return CarnivalPictureBookNode