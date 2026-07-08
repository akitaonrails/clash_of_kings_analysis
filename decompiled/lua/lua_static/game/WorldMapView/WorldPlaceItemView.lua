local WorldPlaceItemView = class("WorldPlaceItemView",
    function()
        return PopupBaseView:create()
    end
)
WorldPlaceItemView.__index = WorldPlaceItemView

function WorldPlaceItemView:create(data, callback)
    local ret = WorldPlaceItemView.new()
    if ret:initView(data, callback) == false then
        return
    end

    return ret
end

function WorldPlaceItemView:initView(data, callback)
    -- dump(data, "WorldPlaceItemView:initView data is: ")
    if self:init(true, 0) == false then
        dump("RandomLibao init error")
        return false    
    end
    self.m_callBack = callback
    self.m_gridNum = data.gridNum
    self:setIsHDPanel(true)
    self:call("setModelLayerOpacity", 0)
    local realSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(realSize)
    local baseNode = cc.Node:create()
    self.baseNode = baseNode
    self:addChild(baseNode)
    if CCCommonUtilsForLua:isIosAndroidPad() then
        -- baseNode:setScale(WORLD_DEFAULT_HD_SCALE)
        self.beHD = true
    end

    -- _tile_width = 256
    -- _tile_height = 128
    local m_picNode = cc.Node:create()
    m_picNode:setContentSize(cc.size(_tile_width * 2, _tile_height * 2))
    m_picNode:setAnchorPoint(cc.p(0, 0))

    local tilePoint = data.tilePoint or WorldController:call("getInstance"):getProperty("selfPoint")
    local viewPoint = WorldController:call("getInstance"):call("getInLayerPoint", tilePoint)
    viewPoint = cc.p(viewPoint.x-_tile_width * 1.5, viewPoint.y-_tile_height)
    m_picNode:setPosition(viewPoint)
    
    self.m_showNode = cc.Node:create()
    baseNode:addChild(self.m_showNode, 1)
    baseNode:addChild(m_picNode, 2)

    if self.beHD then
        local m_cityNode = cc.Node:create()
        m_picNode:addChild(m_cityNode)
        m_cityNode:setScale(WORLD_DEFAULT_HD_SCALE)
        m_cityNode:setPosition(cc.p(-_tile_width * (WORLD_DEFAULT_HD_SCALE - 1),-_tile_height * (WORLD_DEFAULT_HD_SCALE - 1)))
        self.m_cityNode = m_cityNode
    end

    local function createBtn()
        local menuItem = cc.ControlButton:create()
        if self.beHD then
            menuItem:setPreferredSize(cc.size(200, 80))
            menuItem:setTitleTTFSizeForState(36, CCControlStateNormal)
            menuItem:setTitleTTFSizeForState(36, CCControlStateHighlighted)
            menuItem:setTitleTTFSizeForState(36, CCControlStateDisabled)
        else
            menuItem:setPreferredSize(cc.size(160, 70))
            menuItem:setTitleTTFSizeForState(24, CCControlStateNormal)
            menuItem:setTitleTTFSizeForState(24, CCControlStateHighlighted)
            menuItem:setTitleTTFSizeForState(24, CCControlStateDisabled)
        end
        menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","btn_gold.png"), CCControlStateNormal);
        menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","btn_gold.png"), CCControlStateHighlighted);
        menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite","Btn_grey.png"), CCControlStateDisabled);

        menuItem:setTitleColorForState(cc.c3b(181, 162, 119), CCControlStateNormal)
        menuItem:setTitleColorForState(cc.c3b(181, 162, 119), CCControlStateHighlighted)
        menuItem:setTitleColorForState(cc.c3b(181, 162, 119), CCControlStateDisabled)
        return menuItem
    end

    local m_cancelBtn = createBtn()
    CCCommonUtilsForLua:setButtonTitle(m_cancelBtn, getLang("115021"))
    m_cancelBtn:addHandleOfControlEvent(function(eventName,sender)
                self:onCancelBtnClick()
            end, CCControlEventTouchUpInside)
    m_cancelBtn:setPosition(cc.p(_tile_width - m_cancelBtn:getContentSize().width / 2 -15, 0))
    self.m_cancelBtn = m_cancelBtn

    local m_confirmBtn = createBtn()
    CCCommonUtilsForLua:setButtonTitle(m_confirmBtn, getLang("115302"))
    m_confirmBtn:addHandleOfControlEvent(function(eventName,sender)
                self:onConfirmBtnClick()
            end, CCControlEventTouchUpInside)
    m_confirmBtn:setPosition(cc.p(_tile_width + m_confirmBtn:getContentSize().width / 2+15, 0))
    
    self.m_confirmBtn = m_confirmBtn
    self.m_confirmBtn:setEnabled(false)

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 204, true)

    local bg = CCLoadSprite:call("createSprite","technology_11.png")
    m_picNode:addChild(bg)
    m_picNode:addChild(m_confirmBtn)
    m_picNode:addChild(m_cancelBtn)

    bg:setPosition(cc.p(_tile_width, 0))
    if self.beHD then
        bg:setScaleY(4)
        bg:setScaleX(4)
    else
        bg:setScaleY(4)
        bg:setScaleX(3)
    end

    if data.picNode then
        data.picNode:setPosition(cc.p(_tile_width, _tile_height/2))
        if self.beHD then
            self.m_cityNode:addChild(data.picNode)
        else
            m_picNode:addChild(data.picNode)
        end
    end

    self.m_picNode = m_picNode
    self:refreshShowNode(false)

    self.isMoving = false
    registerNodeEventHandler(self)
    self:registerTouchFuncs()
    return true
end

function WorldPlaceItemView:getMovePoint()
    local winSize = cc.Director:getInstance():getIFWinSize()
    local top = winSize.height - (_tile_height * 2 + 140)
    local down = 140 + DOWN_HEIGHT
    local left = 0
    local right = winSize.width - (_tile_width * 2)
    local posx, posy = self.m_picNode:getPosition()
    local dx = 0
    local dy = 0
    if posx < left then
        dx = left - posx
    elseif posx > right then
        dx = right - posx
    end
    if posy < down then
        dy = down - posy
    elseif posy > top then
        dy = top - posy
    end
    return cc.p(dx, dy)
end

function WorldPlaceItemView:refreshShowNode(isDrag)
    if isDrag == nil then
        isDrag = true
    end
    local m_picNode = self.m_picNode
    local pt = self:getMovePoint()
    if pt.x == 0 and pt.y == 0 then
        self:reDraw()
    else
        local picx,picy = m_picNode:getPosition()
        m_picNode:setPosition(cc.p(picx + pt.x, picy + pt.y))
        local worldMapNode = WorldController:call("getInstance"):call("getMapNode")
        local mx, my = worldMapNode:getPosition()
        if isDrag then
            local maxMove = 15
            local moveDis = math.pow(pt.x, 2) + math.pow(pt.y, 2)
            -- 此处为平方计算，
            if moveDis > math.pow(maxMove, 2) then
                local rate = maxMove / math.sqrt(moveDis)
                pt.x = pt.x * rate
                pt.y = pt.y * rate
            end
            worldMapNode:setPosition(cc.p(mx + pt.x, my + pt.y))
            self:reDraw()
        else
            local moveTo = cc.MoveTo:create(0.2, cc.p(mx + pt.x, my + pt.y))
            local function callback()
                self:reDraw()
            end
            local callfunc = cc.CallFunc:create(callback)
            local sequence = cc.Sequence:create(moveTo, callfunc)
            worldMapNode:runAction(sequence)
        end
    end
end

function WorldPlaceItemView:onEnter()
    self.m_confirmBtn:setTouchPriority(0)
    self.m_cancelBtn:setTouchPriority(0)
end

function WorldPlaceItemView:onExit()

end

function WorldPlaceItemView:reDraw()

    -- dump("WorldPlaceItemView:reDraw is: ")
    local worldMapNode = WorldController:call("getInstance"):call("getMapNode")
    local s = worldMapNode:getScale()
    local function addPic(parent, pt, picName, tag)
        local child = tolua.cast(parent:getChildByTag(tag), "cc.Sprite")
        if child then
            local adSprSF = CCLoadSprite:call("getSF", picName)
            child:setDisplayFrame(adSprSF)
        else
            local spr = CCLoadSprite:call("createSprite",picName)
            spr:setPosition(pt)
            local scale = WorldController:call("getInstance"):call("getMapNode"):getScale()
            spr:setOpacity(200)
            spr:setScale(0.95*s)
            local ft1 = cc.FadeTo:create(1, 50)
            local ft2 = cc.FadeTo:create(1, 200)
            local sequence = cc.Sequence:create(ft1, ft2)
            local action = cc.RepeatForever:create(sequence)
            spr:runAction(action)
            parent:addChild(spr)
        end
    end

    local m_picNode = self.m_picNode

    self.m_showNode:removeAllChildren()
    local picPosX, picPosY = m_picNode:getPosition()
    picPosX = picPosX + _tile_width
    picPosY = picPosY + _tile_height/2

    local mapPosX, mapPosY = worldMapNode:getPosition()
    local centerPt = cc.p((mapPosX - picPosX )/s, (mapPosY - picPosY)/s)
    local mapPtTbl = {}
    mapPtTbl[1] = WorldController:call("getInstance"):call("getTilePointByViewPoint", cc.p(0-centerPt.x, 0-centerPt.y))
    self.m_currentCenterPt = mapPtTbl[1]
    if self.m_gridNum == nil then
        mapPtTbl[2] = cc.p(mapPtTbl[1].x - 1, mapPtTbl[1].y+0)
        mapPtTbl[3] = cc.p(mapPtTbl[1].x - 1, mapPtTbl[1].y-1)
        mapPtTbl[4] = cc.p(mapPtTbl[1].x + 0, mapPtTbl[1].y-1)
    end
    local canRelocate = true
    for i = 1, #mapPtTbl do
        local mPtPos = WorldController:call("getInstance"):call("getViewPointByTilePoint", mapPtTbl[i])
        local pt = cc.p(mapPosX + mPtPos.x * s, mapPosY + mPtPos.y * s)
        local canRelocateFlag = WorldController:call("getInstance"):call("isCanRelocationTile", mapPtTbl[i])
        addPic(self.m_showNode, pt, canRelocateFlag and "green_block.png" or "red_block.png", i)
        if canRelocateFlag == false then
            canRelocate = false
        end
    end
    self.m_confirmBtn:setEnabled(canRelocate)
end

-- 取消
function WorldPlaceItemView:onCancelBtnClick()
    dump("WorldPlaceItemView:onCancelBtnClick 11111111111")
    self:closeSelf()
end

-- 放置
function WorldPlaceItemView:onConfirmBtnClick()
    -- 确认问题
    dump("WorldPlaceItemView:onConfirmBtnClick 11111111111")
    if self.m_currentCenterPt and self.m_callBack then
        local index = WorldController:call("getIndexByPoint", self.m_currentCenterPt)
        dump(index, "WorldPlaceItemView:onConfirmBtnClick 11111111111")

        self.m_callBack(index)
        self:closeSelf()
    end
end

function WorldPlaceItemView:onTouchBegan(x, y)
    -- dump("WorldPlaceItemView:onTouchBegan ~~~~~~00000000000000")
    self.isMoving = false
    if isTouchInside(self.m_picNode, x, y) then
        self.isMoving = true
        self.startX = x
        self.startY = y
        self.movingStartPtX, self.movingStartPtY = self.m_picNode:getPosition()
    end
    return true
end
function WorldPlaceItemView:onTouchMoved(x, y)
    -- dump("WorldPlaceItemView:onTouchMoved ~~~~~~11111111111111")
    if self.isMoving == false or cc.pGetDistance(cc.p(self.startX, self.startY), cc.p(x,y)) < 20 then
        return
    end
    
    local addPt = cc.p(self.movingStartPtX + x - self.startX, self.movingStartPtY + y - self.startY)
    self.m_picNode:setPosition(addPt)
    self:refreshShowNode()
end
function WorldPlaceItemView:onTouchEnded(x, y)
    -- dump("WorldPlaceItemView:onTouchEnded ~~~~~~2222222222222")
    if not isTouchInside(m_picNode, x, y) and not self.isMoving and not isTouchInside(self.m_confirmBtn, x, y) then
        isMoving = false
        self:closeSelf()
        return
    end
    isMoving = false
end

return WorldPlaceItemView

