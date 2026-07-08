local superClass = cc.Node
local AlchemyWorkShopBubble = class("AlchemyWorkShopBubble",superClass)
local AwsRedDotMgr = require("game.workShop.Alchemy2024.AlchemyWorkShopCtl"):getInstance()

function AlchemyWorkShopBubble:init( )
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
        {"but_03.png","icon_workShop.png","clickAwhouseGetRwd"},
        {"but_03.png","icon_alchemyHouse.png","clickAwsf"},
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


function AlchemyWorkShopBubble:setPosition(pos)
    if self.m_floatAct then
        self:stopAction(self.m_floatAct)
    end
    local px, py = pos.x, pos.y
    superClass.setPosition(self, pos)
   
    self.m_floatAct = self:runAction(utils.getShakeAction(0.1, 5))--5
end

-- 作坊制作领取
function AlchemyWorkShopBubble:clickAwhouseGetRwd()
    if SceneController:call("isHFViewPortModel") then
        return
    end

    CCSafeNotificationCenter:postNotification("postOnRecClick", CCInteger:create(FUN_BUILD_WORKSHOP))
end

function AlchemyWorkShopBubble:clickAwsf()
    if SceneController:call("isHFViewPortModel") then
        return
    end
    local view = Drequire("game.workShop.Alchemy2024.AlchemyWorkShopView"):create()
    PopupViewController:addPopupInView(view)
end

function AlchemyWorkShopBubble:stopToggleAct()
    if self.m_toggleAct then
        self:stopAction(self.m_toggleAct)
        self.m_toggleAct = nil
    end
end

function AlchemyWorkShopBubble:toggleIndexSet()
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

function AlchemyWorkShopBubble:showIdx(idx)
    for i, v in ipairs(self.m_btns) do
        if i == 1 then
            local recPic = self:updRecIcon(v)
            local node = self:getChildByTag(100011)
            if node then
                node:setVisible(not string.isNilOrEmpty(recPic))
            end
        end
        v:setVisible(i == idx)
    end
end

function AlchemyWorkShopBubble:onRedDotChange(event_tbl)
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

function AlchemyWorkShopBubble:onCleanup()
    require('game.workShop.Alchemy2024.AlchemyWorkShopRedDotMgr').getInstance():getRedDotChangeEvent():remove(self.onRedDotChange, self)
end

function AlchemyWorkShopBubble:getMgrIns()
    return require('game.workShop.Alchemy2024.AlchemyWorkShopRedDotMgr').getInstance()
end


function AlchemyWorkShopBubble:createIcon( bgFrameName, fSprName, clickEventName )
    local tn = cc.Node:create()
    local root = tn
    local fSprBg = CCLoadSprite:call('createSprite', bgFrameName)
	root:addChild(fSprBg)
    if clickEventName == "clickAwhouseGetRwd" then
        local recIcon = CCLoadSprite:call('createSprite', fSprName)
        recIcon:setTag(10001)
        root:addChild(recIcon)
        local yesSpr= CCLoadSprite:call('createSprite', 'green_yes.png')
        yesSpr:setPosition(cc.p(4,-20))
        root:addChild(yesSpr)

        local recBtn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', "blankFrame.png"))
        recBtn:setPreferredSize(CCSize(220, 150))
        recBtn:setAnchorPoint(ccp(0.5, 0.5))
        recBtn:setTouchPriority(4)
        recBtn:setSwallowsTouches(false)
        recBtn:addHandleOfControlEvent(utils.handler( self, self[clickEventName], clickEventName ), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
        recBtn:setVisible(false)
        recBtn:setTag(100011)
        recBtn:setPosition(cc.p(15,-160))
        self:addChild(recBtn)
    else
        local fSpr = CCLoadSprite:call('createSprite', fSprName)
        fSpr:setScale(0.8)
        root:addChild(fSpr)
    end
   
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

function AlchemyWorkShopBubble:updRecIcon(node)
    local pic = self:getMgrIns().recPic
    if string.isNilOrEmpty(pic) then return end
    local icon = node:getChildByTag(10001)
    local frame = CCLoadSprite:call("getSF", pic )
    if icon and frame then
        icon:setSpriteFrame(frame)
    end
    return pic
end

return AlchemyWorkShopBubble