

local NewAllianceBossPlaceView = class('NewAllianceBossPlaceView',
    function()
        return PopupBaseView:create()
    end
)
NewAllianceBossPlaceView.__index = NewAllianceBossPlaceView

function NewAllianceBossPlaceView.create (params)
    local ret = NewAllianceBossPlaceView.new(params)
    if ret and ret:initView() then
        return ret
    end
    return nil
end

function NewAllianceBossPlaceView:ctor (params)
    self.m_tileIdx = tonumber(params.index)
    self.m_uid = params.uid
    MyPrint('NewAllianceBossPlaceView:ctor', params.index)
end

function NewAllianceBossPlaceView:initView ()
    if not self:init(true, 0) then
        MyPrint("NewAllianceBossPlaceView init error")
        return false
    end
    
    self:setIsHDPanel(true)
    self.isMoving = false
    self:call("setModelLayerOpacity", 0)
    self:setContentSize(cc.Director:getInstance():getIFWinSize())
    self.m_picNode = CCNode:create()
    self.m_picNode:setContentSize(CCSize(_tile_width * 2, _tile_height * 2))
    self.m_picNode:setAnchorPoint(ccp(0, 0))
    local testPoint = cc.pAdd(PopupViewController:call('getInstance'):call('getTouchPoint'), ccp(-_tile_width, -_tile_height))
    
    local tilePoint = WorldController:call('getPointByIndex', self.m_tileIdx)
    MyPrint('tilePoint ' .. tilePoint.x .. ' ' .. tilePoint.y)
    local viewPoint = self:getInLayerPoint(tilePoint)
    MyPrint('viewPoint ' .. viewPoint.x .. ' ' .. viewPoint.y)
    viewPoint = ccp(viewPoint.x - _tile_width * 1.5, viewPoint.y - _tile_height)
    self.m_picNode:setPosition(viewPoint)
    
    self.m_cityNode = CCNode:create()
    local mapIndex = 3
    WorldMapView:call('createCityNode', self.m_picNode, self.m_cityNode, mapIndex, 5905454)

    self.m_cancelBtn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', 'btn_yellow.png'))
    CCCommonUtilsForLua:call('setButtonTitle', self.m_cancelBtn, _lang('115021'))
    self.m_cancelBtn:addHandleOfControlEvent(function(...) self:onCancelBtnClick() end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    
    self.m_confirmBtn = CCControlButton:create(CCLoadSprite:call('createScale9Sprite', "btn_gold.png"))
    self.m_confirmBtn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "btn_gold.png"), CCControlStateHighlighted)
    self.m_confirmBtn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "Btn_grey.png"), CCControlStateDisabled)
    self.m_confirmBtn:addHandleOfControlEvent(function(...) self:onConfirmBtnClick() end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    CCCommonUtilsForLua:call('setButtonTitleColor', self.m_confirmBtn, ccc3(181, 162, 119))
    CCCommonUtilsForLua:call('setButtonTitle', self.m_confirmBtn, _lang("115302"))

    local bg = CCLoadSprite:call('createSprite', 'technology_11.png')
    self.m_picNode:addChild(bg)
    self.m_picNode:setScale(0.7)
        
    if CCCommonUtilsForLua:call('isIosAndroidPad') then
        self.m_picNode:addChild(self.m_cityNode)
        self.m_cityNode:setScale(WORLD_DEFAULT_HD_SCALE)
        self.m_cityNode:setPosition(-_tile_width * (WORLD_DEFAULT_HD_SCALE - 1), -_tile_height * (WORLD_DEFAULT_HD_SCALE - 1))
        
        self.m_cancelBtn:setPreferredSize(CCSize(160, 70))
        self.m_cancelBtn:setScaleX(2.1)
        self.m_cancelBtn:setScaleY(1.7)
        
        self.m_confirmBtn:setPreferredSize(CCSize(160, 70))
        self.m_confirmBtn:setScaleX(2.1)
        self.m_confirmBtn:setScaleY(1.7)

        -- local hint = CCLabelIF:call("create")
        -- -- hint:call("setString", "+1")
        -- self.ui.m_btnLabel = CCLabelIF:create(_lang("115302"))
        -- self.ui.m_btnLabel:call('setFontSize', 32)
        -- self.ui.m_btnLabel:call('setColor', ccc3(181, 162, 119))
        
        self.m_picNode:addChild(self.m_cancelBtn)
        self.m_cancelBtn:setPosition(_tile_width - self.m_cancelBtn:getContentSize().width * self.m_cancelBtn:getScaleX() * 0.5 - 15, 0)
        self.m_picNode:addChild(self.m_confirmBtn)
        self.m_confirmBtn:setPosition(_tile_width + self.m_confirmBtn:getContentSize().width * self.m_confirmBtn:getScaleX() * 0.5 + 15, self.m_cancelBtn:getPositionY())
        -- self.m_picNode:addChild(m_btnLabel)
        -- m_btnLabel:setPosition(self.m_confirmBtn:getPosition())
        -- self.m_btnLabel1 = CCLabelIF:create(_lang("115021"))
        -- self.m_btnLabel1:call('setFontSize', 32)
        -- self.m_btnLabel1:call('setColor', ccc3(181, 162, 119))
        -- self.m_btnLabel1:setPosition(self.m_cancelBtn:getPosition())
        -- self.m_picNode:addChild(m_btnLabel1)
        bg:setPosition(_tile_width, self.m_cancelBtn:getPositionY())
        bg:setScaleY(8)
        bg:setScaleX(5)
    else
        MyPrint('NewAllianceBossPlaceView not isIosAndroidPad')

        CCCommonUtilsForLua:call('setButtonTitleColor', self.m_cancelBtn, ccc3(181, 162, 119))
        self.m_cancelBtn:setPreferredSize(CCSize(160, 70))
        
        self.m_confirmBtn:setPreferredSize(CCSize(160, 70))
        
        self.m_picNode:addChild(self.m_cancelBtn)
        self.m_cancelBtn:setPosition(_tile_width - self.m_cancelBtn:getContentSize().width * 0.5 - 15, 0)
        self.m_picNode:addChild(self.m_confirmBtn)
        self.m_confirmBtn:setPosition(_tile_width + self.m_confirmBtn:getContentSize().width * 0.5 + 15, self.m_cancelBtn:getPositionY())
        bg:setPosition(_tile_width, self.m_cancelBtn:getPositionY())
        bg:setScaleY(4)
        bg:setScaleX(3)
    end
        -- local num = WorldController:getInstance():m_bAAreaCost
        -- local picPath = ""
        -- m_numText = CCLabelIF:create(CC_ITOA(num))
    
        -- self.m_iconNode = CCNode:create()
        -- self.m_picNode:addChild(self.m_iconNode)
        -- self.m_iconNode:setPosition(self.m_confirmBtn:getPositionX() - 30, self.m_confirmBtn:getPositionY() - 15)

    self:addChild(self.m_picNode, 2)
    m_showNode = CCNode:create()
    self:addChild(m_showNode, 1)
    -- self:refreshShowNode(false)
    
    local onNodeEvent = function (event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self.startTouchPt = ccp(0, 0)
    local touchHandle = function (eventType, x, y)
        if eventType == 'began' then
            return self:onTouchBegan(x, y)
        elseif eventType == 'moved' then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    -- self:setSwallowsTouches(false)

    return true
end

function NewAllianceBossPlaceView:onEnter ()
    -- PopupBaseView:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self:setTouchEnabled(true)
    self.m_confirmBtn:setTouchPriority(0)
    self.m_cancelBtn:setTouchPriority(0)
end

function NewAllianceBossPlaceView:onExit ()
    -- PopupBaseView:onExit()
    self:setTouchEnabled(false)
end

function NewAllianceBossPlaceView:onTouchBegan (x, y)
    MyPrint('NewAllianceBossPlaceView:onTouchBegan', x, y)
    if isTouchInside(self.m_picNode, x, y) then
        self.isMoving = true
        self.touchBeginPos = ccp(x, y)
        self.movingStartPt = ccp(self.m_picNode:getPosition())
        MyPrint('self.touchBeginPos', self.touchBeginPos.x, self.touchBeginPos.y)
        dump(self.movingStartPt, 'self.movingStartPt')
    end
    return true
end

function NewAllianceBossPlaceView:onTouchMoved (x, y)
    MyPrint('NewAllianceBossPlaceView:onTouchMoved', x, y)
    if not self.isMoving then
        return
    end
    
    self.touchMoved = true

    local addPt = cc.pSub(ccp(x, y), self.touchBeginPos)
    MyPrint('addPt', addPt.x, addPt.y)
    self.m_picNode:setPosition(cc.pAdd(self.movingStartPt, addPt))
    self:refreshShowNode(true)
end

function NewAllianceBossPlaceView:onTouchEnded (x, y)
    MyPrint('NewAllianceBossPlaceView:onTouchEnded', x, y)
    if not self.touchMoved and isTouchInside(self.m_confirmBtn, x, y) then
        self:doBuy()
        return
    end
    if not self.touchMoved and isTouchInside(self.m_cancelBtn, x, y) then
        self:call('closeSelf')
        return
    end
    if not isTouchInside(self.m_picNode, x, y) and not self.isMoving and not isTouchInside(self.m_confirmBtn, x, y) then
        self.isMoving = false
        self:call('closeSelf')
        return
    end
    
    self.isMoving = false
    self.touchMoved = false
end

function NewAllianceBossPlaceView:onConfirmBtnClick ()
    self:doBuy()
end

function NewAllianceBossPlaceView:onCancelBtnClick ()
    self:call('closeSelf')
end

function NewAllianceBossPlaceView:getMovePoint ()
    local size = cc.Director:getInstance():getIFWinSize()
    local top = size.height - (_tile_height * 2 + 140)
    local down = 140 + DOWN_HEIGHT
    local left = 0
    local right = size.width - (_tile_width * 2)
    local pos = ccp(self.m_picNode:getPosition())
    local dx = 0
    local dy = 0
    if pos.x < left then
        dx = left - pos.x
    elseif pos.x > right then
        dx = right - pos.x
    end
    
    if pos.y < down then
        dy = down - pos.y
    elseif pos.y > top then
        dy = top - pos.y
    end
    
    return ccp(dx, dy)
end

function NewAllianceBossPlaceView:refreshShowNode (isDrag)
    MyPrint('NewAllianceBossPlaceView:refreshShowNode')
    local mapNode = self:getMapNode()
    if not mapNode then
        return
    end
    local pt = self:getMovePoint()
    if 0 ~= pt.x or 0 ~= pt.y then
        self.m_picNode:setPosition(cc.pAdd(ccp(self.m_picNode:getPosition()), pt))
        if isDrag then
            local maxMove = 15
            local moveDis = math.sqrt(math.pow(pt.x, 2) + math.pow(pt.y, 2))
            if moveDis > maxMove then
                pt = cc.pMul(pt, maxMove / moveDis)
            end
            
            mapNode:setPosition(cc.pAdd(ccp(mapNode:getPosition()), pt))
            self:reDraw(nil)
        else
            local seque = cc.Sequence:create(cc.MoveTo:create(0.2, cc.pAdd(ccp(mapNode:getPosition()), pt)),
                            cc.CallFunc:create(function() self:reDraw() end))
            mapNode:runAction(seque)
        end
    else
        self:reDraw(nil)
    end
end

function NewAllianceBossPlaceView:reDraw (obj)
    local mapNode = self:getMapNode()
    if not mapNode then
        return
    end
    
    local addPic = function (parent, pt, picName, tag)
        if parent:getChildByTag(tag) then
            local sprite = parent:getChildByTag(tag)
            sprite:setDisplayFrame(CCLoadSprite:call('loadResource', picName))
        else
            local sprite = CCLoadSprite:call('createSprite', picName)
            sprite:setPosition(pt)
            local s = mapNode:getScale()
            sprite:setOpacity(200)
            sprite:setScale(0.95 * s)
            local sequene = cc.Sequence:create(cc.FadeTo:create(1, 50), cc.FadeTo:create(1, 200))
            sprite:runAction(cc.RepeatForever:create(sequene))
            parent:addChild(sprite)
        end
    end
    
    m_showNode:removeAllChildren()
    local centerPt = cc.pAdd(ccp(self.m_picNode:getPosition()), ccp(_tile_width, _tile_height * 0.5))
    local s = mapNode:getScale()
    local mapNodePos = ccp(mapNode:getPosition())
    MyPrint('mapNodePos', mapNodePos)
    centerPt = cc.pMul(cc.pSub(mapNodePos, centerPt), 1 / s)
    local mapPt1 = WorldController:call('getTilePointByViewPoint', ccp(-centerPt.x, -centerPt.y))
    self.currentCenterPt = mapPt1
    local mapPt2 = cc.pAdd(mapPt1, ccp(-1, 0))
    local mapPt3 = cc.pAdd(mapPt1, ccp(-1, -1))
    local mapPt4 = cc.pAdd(mapPt1, ccp(0, -1))
    local pt1 = cc.pAdd(mapNodePos, cc.pMul(WorldController:call('getViewPointByTilePoint', mapPt1), s))
    MyPrint('pt1', pt1.x, pt1.y)
    local pt2 = cc.pAdd(mapNodePos, cc.pMul(WorldController:call('getViewPointByTilePoint', mapPt2), s))
    local pt3 = cc.pAdd(mapNodePos, cc.pMul(WorldController:call('getViewPointByTilePoint', mapPt3), s))
    local pt4 = cc.pAdd(mapNodePos, cc.pMul(WorldController:call('getViewPointByTilePoint', mapPt4), s))
    local canRelocateFlag1 = self:isCanRelocationTile(mapPt1)
    local canRelocateFlag2 = self:isCanRelocationTile(mapPt2)
    local canRelocateFlag3 = self:isCanRelocationTile(mapPt3)
    local canRelocateFlag4 = self:isCanRelocationTile(mapPt4)
    
    local vector = {}
    table.insert(vector, mapPt1)
    table.insert(vector, mapPt2)
    table.insert(vector, mapPt3)
    table.insert(vector, mapPt4)
    
    if canRelocateFlag1 and canRelocateFlag2 and canRelocateFlag3 and canRelocateFlag4 then
        local isInSame = self:isInRelicAndNormalBlock(vector)
        if not isInSame then
            canRelocateFlag1 = false
            canRelocateFlag2 = false
            canRelocateFlag3 = false
            canRelocateFlag4 = false
        end
    end
    
    addPic(m_showNode, pt1, (canRelocateFlag1 and "green_block.png" or "red_block.png"), 1)
    addPic(m_showNode, pt2, (canRelocateFlag2 and "green_block.png" or "red_block.png"), 2)
    addPic(m_showNode, pt3, (canRelocateFlag3 and "green_block.png" or "red_block.png"), 3)
    addPic(m_showNode, pt4, (canRelocateFlag4 and "green_block.png" or "red_block.png"), 4)
    self:enableBtn(canRelocateFlag1 and canRelocateFlag2 and canRelocateFlag3 and canRelocateFlag4)
end

function NewAllianceBossPlaceView:enableBtn (b)
    self.m_confirmBtn:setEnabled(b)
end

function NewAllianceBossPlaceView:isCanRelocationTile (pt)
    local ctl = WorldController:call('getInstance')
    local index = WorldController:call('getIndexByPoint', pt)
    if not ctl:call('isInMap', pt.x, pt.y) then
        -- MyPrint("not ctl:call('isInMap', pt)")
        return false
    end
    
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        -- MyPrint("nil == cityInfo")
        return false
    end
    
    local tempAaid = cityInfo:getProperty('m_aArea_id')
    local playerInfo = GlobalData:call("shared"):getProperty('playerInfo')
    local allianceInfo = playerInfo:getProperty('allianceInfo')
    if tempAaid ~= '' and tempAaid ~= allianceInfo:getProperty('uid') then
        -- MyPrint("tempAaid ~= '' and tempAaid ~= allianceInfo:getProperty('uid')")
        return false
    end
    
    if cityInfo:getProperty('cityType') ~= WorldCityType.OriginTile then
        -- MyPrint("cityInfo:getProperty('cityType') ~= WorldCityType.OriginTile")
        return false
    end
    
    local cityOriginType = cityInfo:getProperty('cityOriginType')
    if cityOriginType == 'stop' then
        -- MyPrint("cityOriginType == 'stop'")
        return false
    end
    if cityOriginType == 'neutrally' then
        -- MyPrint("cityOriginType == 'neutrally'")
        return false
    end
    
    if not cityInfo:getProperty('m_isInAArea') then
        -- MyPrint("not cityInfo:getProperty('m_isInAArea')")
        --return false
    end
    if not cityInfo:getProperty('m_isMyAArea') then
        -- MyPrint("not cityInfo:getProperty('m_isMyAArea')")
        --return false
    end
    if not cityInfo:getProperty('m_forceActive') then
        -- MyPrint("not cityInfo:getProperty('m_forceActive')")
        --return false
    end
    
    return true
end

function NewAllianceBossPlaceView:doBuy ()
    local idx = WorldController:call('getIndexByPoint', self.currentCenterPt)
    -- local cmd = Drequire('game.allianceTerritory.AllianceHospitalCmd')('create', idx)
    -- cmd:sendAndRelease()

    local ctrl = require("game.allianceTerritory.AllianceTerritoryController").getInstance()
    ctrl:createTerritoryBuilding(self.m_uid, idx)

    self:call('closeSelf')
end

function NewAllianceBossPlaceView:isInRelicAndNormalBlock (vector)
    local ctl = WorldController:call('getInstance')
    local typeStr = ""
    for k,pt in pairs(vector) do 
        local index = WorldController:call('getIndexByPoint', pt)
        local cityInfo = WorldController:call("getCityInfoByIndex", index)
        if cityInfo == nil then
            return false
        end

        local landType = cityInfo:getProperty('cityOriginType')
        if typeStr == "" then
            typeStr = landType
        end
        
        if landType == "neutrally" and typeStr ~= landType then
            return false
        end
    end
    
    return true
end

function NewAllianceBossPlaceView:getMapScale ()
    local worldMap = WorldMapView:call('instance')
    local _scale = 1
    if worldMap then
        _scale = worldMap:call('getMapScale')
    end
    
    return _scale
end

function NewAllianceBossPlaceView:getInLayerPoint (tilePoint)
    local worldMap = WorldMapView:call('instance')
    if worldMap then
        return cc.pAdd(worldMap:call('getMapPosition'), cc.pMul(WorldController:call('getViewPointByTilePoint', tilePoint), self:getMapScale()))
    end
    return ccp(0, 0)
end

function NewAllianceBossPlaceView:getMapNode ()
    local mapNode = WorldController:call('getInstance'):call('getMapNode')
    if mapNode then
        return mapNode
    end
    return nil
end

return NewAllianceBossPlaceView

