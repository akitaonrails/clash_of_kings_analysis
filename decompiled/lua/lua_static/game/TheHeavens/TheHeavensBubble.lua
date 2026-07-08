-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
local superClass = cc.Node
local TheHeavensBubble = class("TheHeavensBubble",superClass)

function TheHeavensBubble:init( )
    self.m_btns = {}
    self.m_idxSet = {}
    self.m_toggleAct = nil
    self.m_curShowIdx = 1
    self.m_changeTime = 5 -- 5 秒切换

    self.m_dotKeys = self:getMgrIns():getDotKeys()

    local root = self

    local px,py = root:getPosition()
    -- self.m_floatAct = root:runAction(utils.getUpDownAction(px,py + 25,py,1))
    cc.SpriteFrameCache:getInstance():addSpriteFrames('Dungeon_face/dungeon_bg_face.plist')
    
    local btns = {
        {"bnt_02.png","IB_tiankongzhijing_shengji_icon.png","clickLvlup"},
        {"bnt_02.png","IB_tiankongzhijing_tansuo_icon.png","clickRwd"},
        {"bnt_02.png","IB_feedback_wsj.png","clickTask"},
    }
    for _, v in ipairs(btns) do
        local btn = self:createIcon(v[1],v[2],v[3])
        self:addChild(btn)

        btn:setVisible(false)
        table.insert(self.m_btns, btn)
    end

    local function onNodeEvent(event)
        if event == "cleanup" then
            self:onCleanup()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self:getMgrIns():getRedDotChangeEvent():add(self.onRedDotChange, self)
end


function TheHeavensBubble:setPosition(pos)
    if self.m_floatAct then
        self:stopAction(self.m_floatAct)
    end
    local px, py = pos.x, pos.y
    superClass.setPosition(self, pos)
    -- local pre_setPosition = self.setPosition

    -- pre_setPosition(self, pos)

    self.m_floatAct = self:runAction(utils.getUpDownAction(px,py + 25,py,1))
end

function TheHeavensBubble:clickLvlup()
    if SceneController:call("isHFViewPortModel") then
        return
    end
    local view = Drequire("game.TheHeavens.TheHeavensMainView"):create("levelup")
    PopupViewController:addPopupInView(view)
end

function TheHeavensBubble:clickRwd()
    if SceneController:call("isHFViewPortModel") then
        return
    end
    local view = Drequire("game.TheHeavens.TheHeavensMainView"):create("discovery")
    PopupViewController:addPopupInView(view)
end

function TheHeavensBubble:clickTask()
    if SceneController:call("isHFViewPortModel") then
        return
    end
    local view = Drequire("game.TheHeavens.TheHeavensMainView"):create("levelup")
    PopupViewController:addPopupInView(view)
end

function TheHeavensBubble:stopToggleAct()
    if self.m_toggleAct then
        self:stopAction(self.m_toggleAct)
        self.m_toggleAct = nil
    end
end

function TheHeavensBubble:toggleIndexSet()
    -- if table.equals(self.m_idxSet, idxSet) then
    --     return
    -- end

    -- self.m_idxSet = idxSet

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

function TheHeavensBubble:showIdx(idx)
    for i, v in ipairs(self.m_btns) do
        v:setVisible(i == idx)
    end
end

function TheHeavensBubble:onRedDotChange(event_tbl)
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

function TheHeavensBubble:onCleanup()
    require('game.TheHeavens.TheHeavensRedDotMgr').getInstance():getRedDotChangeEvent():remove(self.onRedDotChange, self)
end

function TheHeavensBubble:getMgrIns()
    return require('game.TheHeavens.TheHeavensRedDotMgr').getInstance()
end


function TheHeavensBubble:createIcon( bgFrameName, fSprName, clickEventName )
    local tn = cc.Node:create()
    local root = tn

    local fSprBg = CCLoadSprite:call('createScale9Sprite', bgFrameName); --替换背景
    fSprBg:setPreferredSize(CCSizeMake(100, 100))
	root:addChild(fSprBg)

    local fSpr = CCLoadSprite:call('createSprite', fSprName)
    root:addChild(fSpr)
    local px,py = root:getPosition()
	local  btn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', "blankFrame.png"))
    btn:setPreferredSize(CCSize(100, 100))
    btn:setAnchorPoint(ccp(0.5, 0.5))
    btn:setTouchPriority(4)
    root:addChild(btn)
    btn:setSwallowsTouches(false)
    btn:addHandleOfControlEvent(utils.handler( self, self[clickEventName], clickEventName ), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    root:setVisible(false)

    return tn
end

return TheHeavensBubble