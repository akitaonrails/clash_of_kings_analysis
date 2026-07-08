local superClass = cc.Node
local OutlandLegendBubble = class("OutlandLegendBubble",superClass)

function OutlandLegendBubble:init( )
    self.m_btns = {}
    self.m_idxSet = {}
    self.m_toggleAct = nil
    self.m_curShowIdx = 1
    self.m_changeTime = 5 -- 5 秒切换
    self.m_dotKeys = self:getMgrIns():getDotKeys()

    local root = self
    local px,py = root:getPosition()
    cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/dungeon_bg_face.plist')
    local btns = {
        {"but_03.png","epoch_icon.png","openMainView"},--todomark
    }
    for i, v in ipairs(btns) do
        local btn = self:createIcon(v[1],v[2],v[3])
        self:addChild(btn)
        btn:setVisible(false)
        self.m_btns[i] = btn
    end

    local function onNodeEvent(event)
        if event == "cleanup" then
            self:onCleanup()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self:getMgrIns():getRedDotChangeEvent():add(self.onRedDotChange, self)
end

function OutlandLegendBubble:setPosition(pos)
    if self.m_floatAct then
        self:stopAction(self.m_floatAct)
    end
    local px, py = pos.x, pos.y
    superClass.setPosition(self, pos)
   
    self.m_floatAct = self:runAction(utils.getShakeAction(0.1, 5))
end

function OutlandLegendBubble:openMainView()
    if SceneController:call("isHFViewPortModel") then
        return
    end
    local view = Drequire("game.OutlandLegend.OutlandLegendMainView"):create()
    PopupViewController:addPopupView(view)
end

function OutlandLegendBubble:stopToggleAct()
    if self.m_toggleAct then
        self:stopAction(self.m_toggleAct)
        self.m_toggleAct = nil
    end
end

function OutlandLegendBubble:toggleIndexSet()
    if table.isNilOrEmpty( self.m_idxSet ) then
        self:showIdx(0)
        self:stopToggleAct()
        return
    end
    self:stopToggleAct()
    self.m_curShowIdx = 1

    self.m_toggleAct = self:runAction(cc.RepeatForever:create(
        cc.Sequence:create(cc.CallFunc:create(function()
            self:showIdx(self.m_idxSet[self.m_curShowIdx])
            self.m_curShowIdx = (self.m_curShowIdx % #self.m_idxSet) + 1
        end), cc.DelayTime:create(self.m_changeTime))
    ))
end

function OutlandLegendBubble:showIdx(idx)
    for i, v in ipairs(self.m_btns) do
        v:setVisible(i == idx)
    end
end

function OutlandLegendBubble:onRedDotChange(event_tbl)
    if table.isNilOrEmpty(event_tbl) or table.isNilOrEmpty(self.m_dotKeys)  then
        return
    end
    local dot_key = event_tbl.modKey
    local idx = table.findVar( self.m_dotKeys, dot_key )
    local inSet = table.findVar( self.m_idxSet, idx )
    if event_tbl.modType == 'add' then
        if not inSet then
            table.insertWithSort(self.m_idxSet, idx)
            self:toggleIndexSet()
        end
    elseif event_tbl.modType == 'rm' then
        if inSet then
            table.removebyvalue(self.m_idxSet, idx)
            self:toggleIndexSet()
        end
    end
end

function OutlandLegendBubble:onCleanup()
    self:getMgrIns():getRedDotChangeEvent():remove(self.onRedDotChange, self)
end

function OutlandLegendBubble:getMgrIns()
    return require('game.OutlandLegend.OutlandLegendRedDotMgr').getInstance()
end

function OutlandLegendBubble:createIcon( bgFrameName, fSprName, clickEventName )
    local tn = cc.Node:create()
    local root = tn
    local fSprBg = CCLoadSprite:call('createSprite', bgFrameName)
    fSprBg:setPreferredSize(CCSizeMake(100, 100))
	root:addChild(fSprBg)
   
    local px,py = root:getPosition()
	local  btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', "blankFrame.png"))
    btn:setPreferredSize(CCSize(100, 100))
    btn:setAnchorPoint(ccp(0.5, 0.5))
    btn:setTouchPriority(4)
    root:addChild(btn)
    btn:setSwallowsTouches(false)
    btn:addHandleOfControlEvent(utils.handler( self, self[clickEventName], clickEventName ), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    root:setVisible(false)
    root:setScale(1.3)

    return tn
end

return OutlandLegendBubble