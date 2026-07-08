StarrySkyStarFieldDetailUI= class("StarrySkyStarFieldDetailUI", PopupBaseView)

function StarrySkyStarFieldDetailUI:create(starFieldId)
    local node = StarrySkyStarFieldDetailUI.new()
    Drequire("game.NightCity.StarrySky.view.StarrySkyStarFieldDetailUI_ui"):create(node, 0)
    node:initNode(starFieldId)
    return node
end

function StarrySkyStarFieldDetailUI:initNode(starFieldId)
    self.ui.m_pAttributeTitleLabel:setString(getLang("672840"))
    self.ui.m_pAdvanceLabel:setString(getLang("672840"))

    self.starFieldId = starFieldId
    self:createStars()
    self:initTouchEvent()

    self.attributes = {}
    -- self:initAttributesTableView()
end

function StarrySkyStarFieldDetailUI:onEnter()
    gNotifierCenter:listen("starry_sky_field_data_fetched", self.refreshAllAttributes, self)
    self:updateTitleAndBG()
end

function StarrySkyStarFieldDetailUI:onExit()
    gNotifierCenter:ignore("starry_sky_field_data_fetched", self.refreshAllAttributes, self)
end

function StarrySkyStarFieldDetailUI:refreshAllAttributes(data)
    if data.fieldId == self.starFieldId then
        self.starFieldData = data
        self.attributes = {}
        for k,v in pairs(data.effect) do
            table.insert(self.attributes, {effect=k, value=v})
        end
        -- self.m_attribTableView:reloadData()
        self:createLockAndNames(data.starArr)

        self.starFieldLevel = 0
        for k,v in pairs(data.starArr) do
            self.starFieldLevel = self.starFieldLevel + tonumber(v.level)
        end
        self.power = data.power
    end
end

function StarrySkyStarFieldDetailUI:initAttributesTableView()
    local size = self.ui.m_pAttribTableNode:getContentSize()
    self.m_attribTableView = cc.TableView:create(size)
    self.m_attribTableView:setAnchorPoint(0.5, 0.5)
	self.m_attribTableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_attribTableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_attribTableView:setDelegate()
	self.m_attribTableView:registerScriptHandler(function(tab, idx) return self:attributeCellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_attribTableView:registerScriptHandler(function(tab, idx) return self:attributeTableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_attribTableView:registerScriptHandler(function(tab) return self:attributeNumberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_pAttribTableNode:addChild(self.m_attribTableView)
    self.m_attribTableView:reloadData()
end

function StarrySkyStarFieldDetailUI:attributeCellSizeForTable(tab, idx)
    return 500, 30
end

function StarrySkyStarFieldDetailUI:attributeTableCellAtIndex(tab, idx)
    idx = idx + 1
    local cell = tab:dequeueCell()
    if not cell then
        cell = cc.Layer:create()
        local attributeLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
        attributeLabel:setTag(1)
        attributeLabel:setTextColor(cc.c4b(0xec, 0xdc, 0xaa, 0xff))
        attributeLabel:setPosition(50, 0)
        attributeLabel:setAnchorPoint(0, 0.5)
        cell:addChild(attributeLabel)

        local valueLabel = cc.Label:createWithSystemFont("", "Helvetica", 16, cc.size(0.0,0))
        valueLabel:setTag(2)
        valueLabel:setTextColor(cc.c4b(0xff, 0xff, 0xff, 0xff))
        valueLabel:setPosition(460, 0)
        valueLabel:setAnchorPoint(0, 0.5)
        cell:addChild(valueLabel)
    end

    local attributeLabel = cell:getChildByTag(1)
    local desc = getLang(DataController.LuaEffectController:getEffectDescStrNew(self.attributes[idx].effect))
    attributeLabel:setString(desc)

    local valueLabel = cell:getChildByTag(2)
    local effectFormatStr = DataController.LuaEffectController:getEffectFormatStr(self.attributes[idx].effect, self.attributes[idx].value)
    valueLabel:setString(effectFormatStr)
    return cell
end

function StarrySkyStarFieldDetailUI:attributeNumberOfCellsInTableView(tab)
    return #self.attributes
end

function StarrySkyStarFieldDetailUI:updateTitleAndBG()
    local fieldModel = StarrySkyController.getInstance():getStarFieldModel()
    local fieldConfig = fieldModel:getStarFieldById(self.starFieldId)
    self.ui.m_pTitleLabel:setString(getLang(fieldConfig.name))
    self.ui.m_pStarBG2:setSpriteFrame(fieldConfig.bg_image..".png")

    self.attributes = {}
    -- self.m_attribTableView:reloadData()
    StarrySkyController.getInstance():reqStarFieldData(self.starFieldId)
end

function StarrySkyStarFieldDetailUI:createStars()
    local lineLayer = cc.Node:create()
    local starLayer = cc.Node:create()
    local spineLayer = cc.Node:create()
    self.ui.m_pStarBG2:addChild(lineLayer)
    self.ui.m_pStarBG2:addChild(starLayer)
    self.ui.m_pStarBG2:addChild(spineLayer)
    local starBaseModel = StarrySkyController.getInstance():getStarBaseModel()
    local stars = starBaseModel:getStarFieldStars(self.starFieldId)
    local _rootPath = CCFileUtils:sharedFileUtils():getWritablePath()
    local json = _rootPath .. "dresource/sk_StarrySkyBloom.json"
    local atlas = _rootPath .. "dresource/sk_StarrySkyBloom_Spine.atlas"
    local a = cc.FileUtils:getInstance():isFileExist(json)
    a = cc.FileUtils:getInstance():isFileExist(atlas)
    if stars then
        local sz = self.ui.m_pStarBG2:getContentSize()
        for k,v in pairs(stars) do
            local star = CCLoadSprite:createSprite(v.icon..".png")
            star:setScale(0.88)
            star:setPosition(v.position.x, sz.height - v.position.y)
            starLayer:addChild(star)

            local bloom = IFSkeletonAnimation:call("create", json, atlas)
            bloom:setAnimation(0, "animation", true)
            bloom:setPosition(v.position.x, sz.height - v.position.y)
            spineLayer:addChild(bloom)

            local startPos = ccp(v.position.x, sz.height - v.position.y)
            for k1,v1 in pairs(v.line) do
                local endPos = stars[v1].position
                endPos = ccp(endPos.x, sz.height - endPos.y)
                local line = self:createLine(startPos, endPos)
                lineLayer:addChild(line)
            end
        end
    end
end

function StarrySkyStarFieldDetailUI:createLockAndNames(starData)
    local starBaseModel = StarrySkyController.getInstance():getStarBaseModel()
    local stars = starBaseModel:getStarFieldStars(self.starFieldId)
    if stars then
        local lockLayer = cc.Node:create()
        local nameBGLayer = cc.Node:create()
        local nameLayer = cc.Node:create()
        self.ui.m_pStarBG2:addChild(nameBGLayer)
        self.ui.m_pStarBG2:addChild(nameLayer)
        self.ui.m_pStarBG2:addChild(lockLayer)
        local sz = self.ui.m_pStarBG2:getContentSize()
        for k,v in pairs(stars) do
            local nameBG = CCLoadSprite:createSprite("Common666_technology_11.png")
            local namePos = ccp(v.position.x, sz.height - v.position.y - 45)
            nameBG:setPosition(namePos)
            nameBGLayer:addChild(nameBG)

            local name = CCLabel:createWithSystemFont("", "Helvetica", 20)
            name:setPosition(namePos)
            nameLayer:addChild(name)
            if starData[k] then
                local callFunc1 = cc.CallFunc:create(function() name:setString(getLang(v.name)) end)
                local fadeIn1 = cc.FadeIn:create(2)
                local fadeOut1 = cc.FadeOut:create(2)
                local callFunc2 = cc.CallFunc:create(function() name:setString(string.format("LV.%d", starData[k].level)) end)
                local fadeIn2 = cc.FadeIn:create(2)
                local fadeOut2 = cc.FadeOut:create(2)
                local sequence = cc.Sequence:create(callFunc1, fadeIn1, fadeOut1, callFunc2, fadeIn2, fadeOut2)
                name:runAction(cc.RepeatForever:create(sequence))
            else
                name:setString(getLang(v.name))
                local lock = CCLoadSprite:createSprite("Common666_icon_lock.png")
                lock:setScale(0.45)
                lock:setPosition(v.position.x, sz.height - v.position.y)
                lockLayer:addChild(lock)
                local fadeIn = cc.FadeIn:create(2)
                local fadeOut = cc.FadeOut:create(2)
                local sequence = cc.Sequence:create(fadeIn, fadeOut)
                name:runAction(cc.RepeatForever:create(sequence))
            end
            local fadeIn = cc.FadeIn:create(2)
            local fadeOut = cc.FadeOut:create(2)
            local sequence = cc.Sequence:create(fadeIn, fadeOut)
            nameBG:runAction(cc.RepeatForever:create(sequence))
        end
    end
end

function StarrySkyStarFieldDetailUI:createLine(startPos, endPos)
    -- local line = cc.Sprite:create("icon_bg_xian.png")
    local line = CCLoadSprite:createSprite("icon_bg_xian.png")
    line:setAnchorPoint(0, 0.5)
    line:setPosition(startPos)
    local sz = line:getContentSize()
    line:setScaleX(ccpDistance(startPos, endPos)/sz.width)
    local angle = math.atan2(endPos.y - startPos.y, endPos.x - startPos.x)
    angle = angle * 180 / math.pi
    line:setRotation(-angle)
    return line
end

function StarrySkyStarFieldDetailUI:initTouchEvent()
    local worldPos = nil
    local function touchHandle( eventType, x, y )
		if eventType == "began" then
            if isTouchInside(self.ui.m_pIgnoreArea, x, y) then return false end
            worldPos = ccp(x, y)
			return true
		elseif eventType == "ended" then
            if y - worldPos.y > 30 then
                self:sweepUp()
            elseif y - worldPos.y < -30 then
                self:sweepDown()
            end
			return true
		end
    end
    self.ui.m_pTouchLayer:registerScriptTouchHandler(touchHandle)
    self.ui.m_pTouchLayer:setTouchEnabled(true)
    self.ui.m_pTouchLayer:setSwallowsTouches(false)
end

function StarrySkyStarFieldDetailUI:getNextUnlockedFieldId(currFieldId, reverse)
    local fieldModel = StarrySkyController.getInstance():getStarFieldModel()
    local fieldId = fieldModel:getNextFieldId(currFieldId, reverse)
    local playerLevelModel = StarrySkyController.getInstance():getPlayerLevelModel()
    local unlockLevel = playerLevelModel:getStarFieldUnlockLevel(fieldId)
    local playerLevel = StarrySkyController.getInstance():getPlayerData():getLevel()
    if playerLevel < unlockLevel then
        return self:getNextUnlockedFieldId(fieldId, reverse)
    else
        return fieldId
    end
end

function StarrySkyStarFieldDetailUI:sweepUp()
    -- local nextFieldId = fieldModel:getNextFieldId(self.starFieldId, false)
    local nextFieldId = self:getNextUnlockedFieldId(self.starFieldId, false)
    if self.starFieldId == nextFieldId then return end

    self.starFieldId = nextFieldId
    self:preSwitchUpAnim()
    self:runSwitchUpAnim()
end

function StarrySkyStarFieldDetailUI:sweepDown()
    -- local nextFieldId = fieldModel:getNextFieldId(self.starFieldId, true)
    local nextFieldId = self:getNextUnlockedFieldId(self.starFieldId, true)
    if self.starFieldId == nextFieldId then return end
    
    self.starFieldId = nextFieldId
    self:preSwitchDownAnim()
    self:runSwitchDownAnim()
end

function StarrySkyStarFieldDetailUI:preSwitchUpAnim()
    local fieldModel = StarrySkyController.getInstance():getStarFieldModel()
    local fieldConfig = fieldModel:getStarFieldById(self.starFieldId)
    self.ui.m_pStarBG1:setSpriteFrame(fieldConfig.bg_image..".png")
end

function StarrySkyStarFieldDetailUI:preSwitchDownAnim()
    self.ui.m_pStarBG1:setSpriteFrame(self.ui.m_pStarBG2:getSpriteFrame())
    local fieldModel = StarrySkyController.getInstance():getStarFieldModel()
    local fieldConfig = fieldModel:getStarFieldById(self.starFieldId)
    self.ui.m_pStarBG2:setSpriteFrame(fieldConfig.bg_image..".png")
end

function StarrySkyStarFieldDetailUI:runSwitchUpAnim()
    self.ui.m_pTouchLayer:setTouchEnabled(false)
    self.ui.m_pStarBG2:removeAllChildren()
    local x,y = self.ui.m_pStarBG2:getPosition()

    local animTime = 0.2
    local sp1FadeIn = cc.FadeIn:create(animTime)
    local sp1Scale = cc.ScaleTo:create(animTime, 1)
    local sp1MoveBy = cc.MoveBy:create(animTime, ccp(0, 500))

    local sp2FadeOut = cc.FadeOut:create(animTime)
    local sp2Scale = cc.ScaleTo:create(animTime, 0.8)
    local sp2MoveBy = cc.MoveBy:create(animTime, ccp(0, 500))

    self.ui.m_pStarBG1:setScale(0.6)
    self.ui.m_pStarBG1:setPositionY(y - 500)

    local sp1Anim = cc.Spawn:create(sp1FadeIn, sp1Scale, sp1MoveBy)
    local sp2Anim = cc.Spawn:create(sp2FadeOut, sp2Scale, sp2MoveBy)
    self.ui.m_pStarBG1:runAction(sp1Anim)
    self.ui.m_pStarBG2:runAction(cc.Sequence:create(sp2Anim, cc.CallFunc:create(function()
        self:switchFinished(y)
    end)))
end

function StarrySkyStarFieldDetailUI:runSwitchDownAnim()
    self.ui.m_pTouchLayer:setTouchEnabled(false)
    self.ui.m_pStarBG2:removeAllChildren()
    local x,y = self.ui.m_pStarBG2:getPosition()

    local animTime = 0.2
    local sp1FadeOut = cc.FadeOut:create(animTime)
    local sp1Scale = cc.ScaleTo:create(animTime, 0.8)
    local sp1MoveBy = cc.MoveBy:create(animTime, ccp(0, -500))

    local sp2FadeIn = cc.FadeIn:create(animTime)
    local sp2Scale = cc.ScaleTo:create(animTime, 1)
    local sp2MoveBy = cc.MoveBy:create(animTime, ccp(0, -500))

    self.ui.m_pStarBG2:setScale(0.6)
    self.ui.m_pStarBG2:setPositionY(y + 500)

    local sp1Anim = cc.Spawn:create(sp1FadeOut, sp1Scale, sp1MoveBy)
    local sp2Anim = cc.Spawn:create(sp2FadeIn, sp2Scale, sp2MoveBy)
    self.ui.m_pStarBG1:runAction(sp1Anim)
    self.ui.m_pStarBG2:runAction(cc.Sequence:create(sp2Anim, cc.CallFunc:create(function()
        self:switchFinished(y)
    end)))
end

function StarrySkyStarFieldDetailUI:switchFinished(originY)
    self.ui.m_pStarBG1:setPositionY(originY)
    self.ui.m_pStarBG1:setOpacity(255)
    self.ui.m_pStarBG1:setScale(1)
    self.ui.m_pStarBG2:setPositionY(originY)
    self.ui.m_pStarBG2:setOpacity(255)
    self.ui.m_pStarBG2:setScale(1)
    performWithDelay(self, function()
        self:createStars()
        self:updateTitleAndBG()
        self.ui.m_pTouchLayer:setTouchEnabled(true)
    end, 0.05)
end

function StarrySkyStarFieldDetailUI:onReturnButtonClicked()
    self:call("closeSelf")
end

function StarrySkyStarFieldDetailUI:onHelpClicked()
    LuaController:call("showFAQ", StarrySkyController.faqID)
end

function StarrySkyStarFieldDetailUI:onAdvanceClicked()
    if self.starFieldData then
        local view = Drequire("game.NightCity.StarrySky.view.StarrySkyStarLevelExplainUINew"):create(self.starFieldData)
        PopupViewController:addPopupView(view)
    end
end

return StarrySkyStarFieldDetailUI