local dotDistance = 27
local dotSpTag = 999
local CityStyleView = class("CityStyleView", PopupBaseView)

function CityStyleView:ctor(showType)
    Drequire("game.civilization.CityStyle.CityStyleView_ui"):create(self, 1)
    self.showType = showType or 1
    self:initView()
end

function CityStyleView:initView()
    CCLoadSprite:call("doResourceByCommonIndex", "600", true)
	CCLoadSprite:call("doResourceByCommonIndex", "601", true)
    
    registerTouchHandler(self)

    self.xmlData = CCCommonUtilsForLua:getGroupByKey("inner_city_style")
    if not self.xmlData then return end

    self.styleNum = 0
    self.styleData = {}

    local function callback(style) 
        return self.nowStyle == atoi(style) 
    end

    for _, data in ipairs4ScatteredT(self.xmlData) do
        data.cb = callback
        table.insert(self.styleData, data)
    end

    self.styleNum = table.getn(self.styleData)
    
    local playerInfo = GlobalData:call("getPlayerInfo")
    self.cityStyle = playerInfo:call("getInnerCitySkin")
    self.nowStyle = self.cityStyle

    --未选择 根据策划配置推荐
    if self.nowStyle == 0 then
        self.nowStyle = self:recommendSyle()
    end

    self.nowData = self.styleData[self.nowStyle]
    if not self.nowData then return end
                
    if self.showType == 0 then
        LogController:sendBiEvent("new_user_process_order", {flag = "index_2_start"})
        self.ui.m_closeButton:setVisible(false)
        self.ui.m_btnAccount:setVisible(true)
    else
        self.ui.m_closeButton:setVisible(true)
        self.ui.m_btnAccount:setVisible(false)
    end

    if BeginnerStoryMgr:isInBeginnerStory() then 
        self.ui.m_btnAccount:setVisible(false)
    end

    if GlobalData:call("shared"):getProperty("analyticID") == "cn3" or GlobalData:call("isXiaoMiPlatForm") then 
        self.ui.m_btnAccount:setVisible(false)
    end

    local midSize = self.ui.m_particleNode:getContentSize()
    self.partileNode = cc.Node:create()
    self.ui.m_particleNode:addChild(self.partileNode)
    self.partileNode:setPosition(midSize.width * 0.5, midSize.height * 0.5)

    local size = self.ui.m_titleLabel:getContentSize()
    local height = size.height > 52 and size.height + 18 or 52
    self.ui.m_titleBg:setPreferredSize(cc.size(524, height))

    if getIsLowView() then
        local winSize = cc.Director:getInstance():getIFWinSize()
        local scaleValue = winSize.height / 1136
        self:setScale(scaleValue)
        self:setAnchorPoint(ccp(0.5, 0.5))
        self:setPosition(winSize.width / 2, winSize.height / 2)
    
        self.ui.m_bgNode:setScale(1 / scaleValue)
    else
        local frameSize = cc.Director:getInstance():getOpenGLView():getFrameSize() 
        if frameSize.height > 1138 then
            self.ui.m_bgNode:setScale(frameSize.height / 1138) 
        end
    end

    self:addDownScrollToNode()
    self:addCommonDot()
    self:refreshStyle()
end

function CityStyleView:recommendSyle()
    local country = PlayerInfoController:getRegCountry()
    local language = CCCommonUtilsForLua:call("getLanguage")

    for _, data in ipairs(self.styleData) do
        local cSolts = splitString(data.country, ";")
        local lSolts = splitString(data.language, ";")

        local match1 = false
        local match2 = false
        for _, cou in ipairs(cSolts) do
            if country == cou then
                match1 = true
                break
            end
        end

        for _, lan in ipairs(lSolts) do
            if language == lan then
                match2 = true
                break
            end
        end

        if match1 and match2 then
            return atoi(data.civilization_type)
        end
    end

    return 1
end

function CityStyleView:refreshParticle(  )
    local nowStyle = self.nowStyle
    self.partileNode:removeAllChildren()
    
    if nowStyle < 6 then
        local partileTbl = {
            {
                {300, 0},
                {320,-250},
                {330,50},
                {210, 35}
            },
            {
                {635, 1150},
                {334, 115},
                {692, 1147},
                {637, 128}
            },
            {
                {320, 586},
                {320, 594},
                {791, 880},
                {0,0}
            },
            {
                {300, 0},
                {320,-250},
                {330,50},
                {210, 35}
            },
            {
                {640, 600},
            },
        }

        local nameTbl = {"zhongshiji", "weijing", "riben", "zhongshiji", "xinyue"}
        for i, par in ipairs(partileTbl[nowStyle]) do
            local particle = ParticleController:call("createParticle", nameTbl[nowStyle] .. i)
            particle:setPosition(par[1] - 320, par[2] - 568)
            particle:setContentSize(cc.size(9999, 9999))
            self.partileNode:addChild(particle)

            if nowStyle == 4 then particle:setRotation(180) end
        end
    end
end

function CityStyleView:refreshStyle()
    self.nowData = self.styleData[self.nowStyle]
    self.ui.m_styleName:setString(getLang(self.nowData.name))
    
    local sf = CCLoadSprite:call("loadResource", self.nowData.citypreview .. ".png")
    if sf then 
        self.ui.m_stylePreview:setSpriteFrame(sf) 
        self.ui.m_stylePreview:setOpacity(0)

        local fadeIn = cc.FadeIn:create(0.8)
        self.ui.m_stylePreview:stopAllActions()
        self.ui.m_stylePreview:runAction(fadeIn)
    end
    
    local badgePos = {209, 194, 208, 189, 208}
    local badge = string.format("%s_b.png", self.nowData.icon)
    local sf = CCLoadSprite:call("loadResource", badge)
    if sf then 
        self.ui.m_styleBadge:setSpriteFrame(sf) 
        self.ui.m_styleBadge:setOpacity(0)
        self.ui.m_styleBadge:setPositionY(badgePos[self.nowStyle])

        local fadeIn = cc.FadeIn:create(0.8)
        self.ui.m_styleBadge:stopAllActions()
        self.ui.m_styleBadge:runAction(fadeIn)
    end

    local sf = CCLoadSprite:call("loadResource", self.nowData.bg .. ".png")
    if sf then 
        self.ui.m_realBg:setSpriteFrame(sf)
    end

    --point
    local dotSp = self.ui.m_pointNode:getChildByTag(dotSpTag)
    if dotSp then
        dotSp:setPositionX(self.ui.m_pointNode:getChildByTag(self.nowStyle):getPositionX())
    end

    if self.nowStyle == self.cityStyle then
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSelect, getLang("683827"))
        self.ui.m_btnSelect:setEnabled(false)
    else
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSelect, getLang("683826"))
        self.ui.m_btnSelect:setEnabled(true)
    end

    self:refreshDesc()
    self:refreshParticle()
end

function CityStyleView:refreshDesc( )
    self.ui.m_dialogNode:removeAllChildren()

    local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_dialogNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)

    self.ui.m_dialogNode:addChild(scrollView)
    
    -- local msgLabel = cc.Label:createWithSystemFont(getLang("101020"), "Helvetica", 22, cc.size(viewSize.width, 0)) 
    local msgLabel = cc.Label:createWithSystemFont(getLang(self.nowData.desc), "Helvetica", 22, cc.size(viewSize.width, 0)) 
    msgLabel:setColor(cc.c3b(0, 0, 0))
    msgLabel:setAnchorPoint(ccp(0, 0))
    scrollView:addChild(msgLabel)
    local msgHeight = msgLabel:getContentSize().height
    if msgHeight <= viewSize.height then
        scrollView:setTouchEnabled(false)
    end
    scrollView:setContentSize(CCSize(viewSize.width,msgHeight))
    scrollView:setContentOffset(ccp(0, viewSize.height - msgHeight))
end

function CityStyleView:cellSizeForTable(tab, idx)
    return 116, 128
end

function CityStyleView:tableCellAtIndex(tab, idx)
    local luaIdx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then 
		cell = Drequire("game.civilization.CityStyle.CityStyleCell").new()
    end
    cell:refreshCell(self.styleData[luaIdx], luaIdx)

    return cell
end

function CityStyleView:numberOfCellsInTableView(tab)
    return table.getn(self.styleData)
end

function CityStyleView:tableCellTouched(tab, cell)
    -- if cell then
    --     self.nowStyle = cell:getStyle()
    --     self:refreshStyle()
    --     CCSafeNotificationCenter:postNotification("msg.cityStyle.select")
    -- end
end

function CityStyleView:addDownScrollToNode()
    local viewSize = self.ui.m_scrollNode:getContentSize()
    self.tableView = cc.TableView:create(viewSize)
    self.tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    self.tableView:setDelegate()
    self.tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.tableView:registerScriptHandler(function(tab, cell) return self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
    self.tableView:reloadData()
    self.ui.m_scrollNode:addChild(self.tableView)
end

function CityStyleView:addCommonDot()
    if self.styleNum > 1 then
        self.ui.m_pointNode:removeAllChildren()
        local leftBeginPos = - (self.styleNum - 1) / 2 * dotDistance
        for i = 1, self.styleNum do
            local pointBg = CCLoadSprite:createSprite("icon_yebiao.png")
            self.ui.m_pointNode:addChild(pointBg)
            pointBg:setTag(i)
            pointBg:setPositionX(leftBeginPos + (i - 1) * dotDistance)
        end
        local dotSp = CCLoadSprite:createSprite("icon_yebiao2.png")
        self.ui.m_pointNode:addChild(dotSp)
        dotSp:setTag(dotSpTag)
        dotSp:setPositionX(self.ui.m_pointNode:getChildByTag(1):getPositionX())
    end
end

function CityStyleView:onClickSelect(  )
    local text = getLang("5530002", getLang(self.nowData.name))
    local nowStyle = tonumber(self.nowData.civilization_type) or 1
    local zoom = self.nowData.zoom
    local time = self.nowData.lens_time

    local function confirmFunc()
        self.waitInterface = GameController:call("showWaitInterface1", self.ui.m_btnSelect)
        require("game.civilization.CityStyle.CityStyleMgr").getInstance():changeStyle(nowStyle, zoom, time, self.showType)
    end
    
    confirmFunc()
end

function CityStyleView:removeWait()
	if self.waitInterface then
		self.waitInterface:call("remove")
		self.waitInterface = nil
	end
end

function CityStyleView:refreshSelect(dict)
    local tbl = dictToLuaTable(dict)
    if tbl and tbl.style then
        self.nowStyle = atoi(tbl.style)
        self:refreshStyle()
        CCSafeNotificationCenter:postNotification("msg.cityStyle.select")
    end
end

function CityStyleView:onEnter()
    CCCommonUtilsForLua:call("setHardExitEnabled", false)
    UIComponent:call("showPopupView", 12)
    registerScriptObserver(self, self.removeWait, "CityStyleView:removeWait")
    registerScriptObserver(self, self.refreshSelect, "CityStyleView:refreshSelect")
end

function CityStyleView:onExit()
    CCCommonUtilsForLua:call("setHardExitEnabled", true)
    unregisterScriptObserver(self, "CityStyleView:removeWait")
    unregisterScriptObserver(self, "CityStyleView:refreshSelect")
end

function CityStyleView:onTouchBegan(x, y)
    if not self:isVisible(true) then return false end

    self.touch_x = x
    self.touch_y = y
    self.isMoving = -1   -- -1未开始，0开始滑动，1向右，2向左
    if isTouchInsideVis(self.ui.m_scrollNode, x, y) then
        return false
    end
    self.isMoving = 0
    return true
end

function CityStyleView:onTouchMoved(x, y)
    if self.isMoving == 0 and ccpSquareDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 200 then
        local offX = math.abs(self.touch_x - x)
        local offY = math.abs(self.touch_y - y)
        if offX > offY then
            if self.touch_x > x then
                self.isMoving = 1
            else
                self.isMoving = 2
            end
        else
            self.isMoving = 3
        end
    elseif self.isMoving == 1 then
    elseif self.isMoving == 2 then
    end
end

function CityStyleView:onTouchEnded(x, y)
    local styleBefore = self.nowStyle
    if self.isMoving == 1 then
        self.nowStyle = self.nowStyle + 1
        if self.nowStyle > self.styleNum then 
            self.nowStyle = 1
        end
    elseif self.isMoving == 2 then
        self.nowStyle = self.nowStyle - 1
        if self.nowStyle < 1 then 
            self.nowStyle = self.styleNum
        end
    end

    if styleBefore ~= self.nowStyle then
        self:refreshStyle()
        CCSafeNotificationCenter:postNotification("msg.cityStyle.select")
    end
end

function CityStyleView:onCloseButtonClick(  )
    -- require("game.civilization.CityStyle.CityStyleMgr").getInstance():showProcess(self.cityStyle)
    SceneController:call("gotoScene", SCENE_ID_MAIN)
end

function CityStyleView:onClickAccount()
    local dic = CCDictionary:create()
    dic:setObject(CCString:create("SetAccountNextView"), "name")
    dic:setObject(CCString:create("2"), "type")
    LuaController:call("openPopViewInLua", dic)
end

return CityStyleView
