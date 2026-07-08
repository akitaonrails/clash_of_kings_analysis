--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                          战场全屏倒计时                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBCountDownView = class("DBCountDownView", cc.Node)

--[[********************************************************************************************
* create -- 构造                                                                               *
*                                                                                             *
*=============================================================================================]]
function DBCountDownView:create(t, force)
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
    local view = DBCountDownView.new()
    view:initView(t, force)
    return view
end

--[[********************************************************************************************
* initView -- 初始化视图                                                                        *
*                                                                                             *
*=============================================================================================]]
function DBCountDownView:initView(t, force)
    if force then 
        self:drawBgLayer()
    end

    self:drawLabelBg()
    self:drawTime(t)
end

--[[********************************************************************************************
* drawLabelBg -- 绘制文本背景图                                                                  *
*                                                                                             *
*=============================================================================================]]
function DBCountDownView:drawLabelBg()
    local winsize = cc.Director:getInstance():getIFWinSize()
    self.spr = CCLoadSprite:call("createSprite", "time_start_bg.png")
    self.spr:setAnchorPoint(0.5, 0.5)
    self.spr:setPosition( winsize.width/2, winsize.height/2)
    self:addChild( self.spr )
    self.spr:setVisible(false)
end

--[[********************************************************************************************
* drawTime -- 绘制屏幕中的倒计时文字，并开始倒计时操作                                               *
*                                                                                             *
*=============================================================================================]]
function DBCountDownView:drawTime(t)
    self.leftTime = tonumber(t)
    self.frame = CCLoadSprite:call("getSF", "time_10.png")

    local winsize = cc.Director:getInstance():getIFWinSize()
    self.numSpr = CCLoadSprite:createSprite("time_10.png")
    self.numSpr:setAnchorPoint(0.5, 0.5)
    self.numSpr:setPosition( winsize.width/2, winsize.height/2)
    self:addChild( self.numSpr )
    self.numSpr:setVisible(false)

    dump("倒计时时间")
    dump(t)
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
    self.m_entry = scheduleLuaScriptFunc(self, self.updateLeftTime)
end

--[[********************************************************************************************
* updateLeftTime -- 倒计时刷新文本，当场景发生变化，倒计时结束，或者切服，立刻删除此面板                  *
*                                                                                             *
*=============================================================================================]]
function DBCountDownView:updateLeftTime()
    if PlayerInfoController:getServerType() ~= ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then 
        self:removeSelf()
        return
    end

    if self.leftTime < 0 then 
        self:removeSelf()
        return
    end

    if self.leftTime <= 10 and self.numSpr:isVisible() == false then 
        self.numSpr:setVisible(true)
        self.spr:setVisible(true)
    end

    dump("倒数10秒")
    dump(self.leftTime)

    if self.leftTime <= 10 then 
        self.frame = CCLoadSprite:call("getSF", "time_"..self.leftTime..".png")
        self.numSpr:setSpriteFrame(self.frame)
    end
    if self.leftTime == 0 then 
        self.frame = CCLoadSprite:call("getSF", "time_start.png")
        self.numSpr:setSpriteFrame(self.frame)
    end

    self.leftTime = self.leftTime - 1
end

--[[********************************************************************************************
* removeSelf -- 关闭计时器，并从显示列表中移除自身节点                                               *
*                                                                                             *
*=============================================================================================]]
function DBCountDownView:removeSelf()
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
    if self ~= nil and tolua.isnull(self) == false and self:getParent() ~= nil then 
        self:removeFromParent()
    end
    
    local state = UIComponent:call("getInstance"):call("getMainUiState")
    if state then 
        UIComponent:call("getInstance"):call("setMainUiState", false)
    end

    DBTerritorialWarController.getInstance().DBCountDownView = nil
end

--[[********************************************************************************************
* drawBgLayer -- 绘制背景层，只有当强制时才调用此方法，它会拦截所有触摸事件                             *
*                                                                                             *
*=============================================================================================]]
function DBCountDownView:drawBgLayer()
    local winsize = cc.Director:getInstance():getIFWinSize()
    self.touchLayer = cc.LayerColor:create(cc.c4b(0x2a, 0x29, 0x2f, 0x00), winsize.width, winsize.height)
    self:addChild(self.touchLayer)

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
    self.touchLayer:setSwallowsTouches(true)
end

function DBCountDownView:onTouchBegan(x, y)
    if self:isVisible() and touchInside(self.touchLayer, x, y) then
        return true
    end
    return false
end

function DBCountDownView:onTouchMoved(x, y)
end

function DBCountDownView:onTouchEnded(x, y)
end

return DBCountDownView