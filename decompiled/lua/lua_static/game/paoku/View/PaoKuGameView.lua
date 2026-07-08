local PaoKuCommon = Drequire("game.paoku.PaoKuCommon")
local PaoKuGameView = class('PaoKuGameView', PopupBaseView)
local PaoKuController = require("game.paoku.PaoKuController").getInstance()

function PaoKuGameView:create(id)
    -- cc.Director:getInstance():setDisplayStats(false)
    PaoKuController:loadGameResource()
    local view = PaoKuGameView.new()
    Drequire("game.paoku.View.PaoKuGameView_ui"):create(view, 1)
    if view:initView(id) then
        return view
    end
end

function PaoKuGameView:initView(id)
    self.m_isOk = false
    self.m_ctrl = Drequire("game.paoku.PaoKuGameController").getInstance() 
    self.m_ctrl:setView(self)
    self:initMap()
    self:initTouchLayer()
    self.ui.m_faqBtn:setVisible(false)

    self:showGuideView(function()
        if not self.m_isOk then
            return false
        end
        self.m_ctrl:startGame(id)
        return true
    end)
    return true
end

function PaoKuGameView:create2()
    local view = PaoKuGameView.new()
    Drequire("game.paoku.View.PaoKuGameView_ui"):create(view, 1)
    if view:initView2() then
        return view
    end
end

function PaoKuGameView:initView2()
    self.m_ctrl = Drequire("game.paoku.PaoKuGameController").getInstance() 
    self.m_ctrl:setView(self)
    self:initMap()
    self:initTouchLayer()

    self:showEditView(function(str, str2)
        self.m_ctrl:startGame(1, str, str2)
    end)
    return true
end

function PaoKuGameView:createWithFileName(fileName)
    PaoKuController:loadGameResource()
    local view = PaoKuGameView.new()
    Drequire("game.paoku.View.PaoKuGameView_ui"):create(view, 1)
    if view:initViewFileName(fileName) then
        return view
    end
end

function PaoKuGameView:initViewFileName(fileName)
    self.m_fileName = fileName
    self.m_isOk = false
    self.m_ctrl = Drequire("game.paoku.PaoKuGameController").getInstance() 
    self.m_ctrl:setView(self)
    self.m_ctrl:getJsonDataAndTotalNum(fileName)
    self:initMap()
    self:initTouchLayer()
    self.ui.m_faqBtn:setVisible(false)

    self:showGuideView(function()
        if not self.m_isOk then
            return false
        end
        self.m_ctrl:startGameWithFileName(fileName)
        return true
    end, { startEnemyPreload = true })

    local ctrl = require("game.paoku.PaoKuController").getInstance()
    ctrl:removeSpineCloud()

    return true
end

function PaoKuGameView:showGuideViewWithFileName()
    self:showGuideView(function()
        self.m_ctrl:startGameWithFileName(self.m_fileName)
        return true
    end)
    SoundController:call("sharedSound"):call("playBGMusic", SoundName.paoku_bg)
end

function PaoKuGameView:showFPS(isShow)
    local gmFlag = PlayerInfoController:getGmFlag()
    if gmFlag ~= 1 then
        return false
    end
    cc.Director:getInstance():setDisplayStats(isShow)
    self.ui.m_displayLayer:setVisible(isShow)
end

function PaoKuGameView:onClikFPS()
    self:showFPS(not self.ui.m_displayLayer:isVisible())
end

function PaoKuGameView:onExit()
    -- self.m_ctrl:purge()
    unregisterScriptObserver(self, "PaoKuGuideView_close")
end

function PaoKuGameView:onEnter()
    UIComponent:call("hideReturnBtn")
    registerScriptObserver(self, self.removeGuide, "PaoKuGuideView_close")
end

function PaoKuGameView:removeGuide()
    if self.m_guideView then
        self.m_guideView = nil
    end
end

-- 触控

function PaoKuGameView:initTouchLayer()
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
end

function PaoKuGameView:onTouchBegan( x, y )
    local sys = self.m_ctrl:getSoldierSystem()
    if sys then
        sys:onTouchBegan(x, y)
    end
	return true
end

function PaoKuGameView:onTouchMoved(x, y)
    local sys = self.m_ctrl:getSoldierSystem()
    if sys then
        sys:onTouchMoved(x, y)
    end
end

function PaoKuGameView:onTouchEnded( x, y )	
    local sys = self.m_ctrl:getSoldierSystem()
    if sys then
        sys:onTouchEnded(x, y)
    end
end

-- 地图相关

function PaoKuGameView:getBulletLayer()
    return self.ui.m_bulletLayer
end

function PaoKuGameView:getPlayerLayer()
    return self.ui.m_playerLayer
end

function PaoKuGameView:getEnemyLayer()
    return self.ui.m_content
end

function PaoKuGameView:getHpBarLayer()
    return self.ui.m_hpbarLayer
end

function PaoKuGameView:getNumberLayer()
    return self.ui.m_numberLayer
end

function PaoKuGameView:getBarrierLayer()
    return self.ui.m_content
end

function PaoKuGameView:getUpEffectLayer()
    return self.ui.m_upEffectLayer
end

function PaoKuGameView:getUpEffectLayer2()
    return self.ui.m_upEffectLayer2
end

function PaoKuGameView:getDownEffectLayer()
    return self.ui.m_downEffectLayer
end

function PaoKuGameView:getLeftBorderPosition()
    local size = self.m_ctrl:getViewSize()
    return size.width/2 - self.m_mapConfig.width, self.m_mapConfig.heightOffset
end

function PaoKuGameView:getRightBorderPosition()
    local size = self.m_ctrl:getViewSize()
    return size.width/2 + self.m_mapConfig.width, self.m_mapConfig.heightOffset
end

-- 测试方法

function PaoKuGameView:createEnemy()
    local birthPoint = cc.p(self.ui.m_enemyBirthPoint:getPosition())
    local x = birthPoint.x + math.random(0, 200) - 100
    local pos = cc.p(x, birthPoint.y)
    self.m_ctrl:createEnemy(1, pos, self.ui.m_content)
end

function PaoKuGameView:createBlock()
    local birthPoint = cc.p(self.ui.m_enemyBirthPoint:getPosition())
    local x = birthPoint.x + math.random(0, 200) - 100
    local pos = cc.p(x, birthPoint.y)
    self.m_ctrl:createBlock(pos)
end

function PaoKuGameView:createBarrel()
    local birthPoint = cc.p(self.ui.m_enemyBirthPoint:getPosition())
    local x = birthPoint.x + math.random(0, 200) - 100
    local pos = cc.p(x, birthPoint.y)
    self.m_ctrl:createBarrel(2, pos)
end

function PaoKuGameView:createSoldier()
    self.m_ctrl:initSoldier()
end

-- ui相关

function PaoKuGameView:showGuideView(callback, opts)
    opts = opts or {}
    local view = Drequire("game.paoku.View.PaoKuGuideView"):create(self.m_ctrl, callback)
    PopupViewController:addPopupView(view)
    self.m_guideView = view
    -- 引导弹出 0.5s 后再开敌方预加载，给引导首帧 / 云过渡留缓冲
    if opts.startEnemyPreload then
        runTimeDelayFunc(self, function()
            if self.m_ctrl then
                self.m_ctrl:scheduleEnemyPreload()
            end
        end, 0.5)
    end
end

function PaoKuGameView:setProgress(num, total)
    self.ui.m_spProgress:setScaleX(num/total)
    self.ui.m_lbScore:setString(num)
    self:showNumberChangeAnimation()
end

function PaoKuGameView:showNumberChangeAnimation()
    self.ui.m_lbScore:stopAllActions()
    local aciton = cc.ScaleTo:create(0.5, 1.5)
    local aciton2 = cc.ScaleTo:create(0.5, 1)
    local seq = cc.Sequence:create(aciton, aciton2)
    self.ui.m_lbScore:runAction(seq)
end

function PaoKuGameView:showResultView(isWin)
    local data = {
        isWin = isWin,
    }
    local view = Drequire("game.paoku.View.PaoKuResulteView"):create(data, self)
    PopupViewController:addPopupView(view)
end

function PaoKuGameView:onCleanup()
    self.m_ctrl:purge()
    PaoKuController:endGame()
    self:showFPS(false)
    if self.m_guideView and "function" == type(self.m_guideView.closeSelf) then
        self.m_guideView:call("closeSelf")
    end
    SoundController:call("sharedSound"):call("playBGMusic", "m_city_new")
end

function PaoKuGameView:onCloseBtnClick()
    local ctrl = require("game.paoku.PaoKuController").getInstance()
    ctrl:showSpineCloud(function()
        PopupViewController:call("goBackPopupView")
        ctrl:hideSpineCloud()
    end)
end

function PaoKuGameView:onPopupReturnClick()
    self.m_ctrl:stop()
    self:onCloseBtnClick()
end

function PaoKuGameView:resetGame()
    self:showGuideView(function()
        self.m_isOk = true
        self.m_ctrl:resetGame()
    end)
end

function PaoKuGameView:onClickBtnOK()
    self:createEnemy()
    -- self:createBlock()
    -- self:createBarrel()
    -- self.m_ctrl:createLevelCtrl(self.m_mapConfig, self)
end

function PaoKuGameView:onClickBtnOK2()
    -- self:createEnemy()
    self.m_ctrl:addSoldier(1)
    -- local view = Drequire("game.paoku.PaoKuGuideView"):create()
    -- PopupViewController:addPopupView(view)
    -- local view = Drequire("game.paoku.PaoKuResulteView"):create({
    --     isWin = true,
    -- })
    -- PopupViewController:addPopupView(view)
    -- self:onCloseBtnClick()
end

function PaoKuGameView:initMap()
    local size = self.m_ctrl:getViewSize()
    local mapConfig = PaoKuCommon.mapConfig[1]
    mapConfig.enemyBirthPos = cc.p(self.ui.m_enemyBirthPoint:getPosition())

    local config = self.m_ctrl:getConfigByType(PaoKuCommon.ConfigurationType.Map)
    if config and config[1] then
        mapConfig.bottom_y = tonumber(config[1].bottom_y)
        mapConfig.collisionStartDistance = tonumber(config[1].collisionStartDistance)
        mapConfig.enemyMinY = mapConfig.bottom_y
    end

    mapConfig.leftRotation = mapConfig.angle
    mapConfig.rightRotation = -mapConfig.angle

    local layerLeft = cc.LayerColor:create(cc.c4b(0xFF, 0xFF, 0xFF, 0xFF), 5, 3000)
    self.ui.m_mapLayer:addChild(layerLeft)
    layerLeft:ignoreAnchorPointForPosition(false)
    layerLeft:setAnchorPoint(cc.p(0.5, 1))
    layerLeft:setPosition(cc.p(size.width/2 - mapConfig.width, size.height - mapConfig.heightOffset))
    layerLeft:setRotation(mapConfig.angle)
    local layerRight = cc.LayerColor:create(cc.c4b(0xFF, 0xFF, 0xFF, 0xFF), 5, 3000)
    self.ui.m_mapLayer:addChild(layerRight)
    layerRight:ignoreAnchorPointForPosition(false)
    layerRight:setAnchorPoint(cc.p(0.5, 1))
    layerRight:setPosition(cc.p(size.width/2 + mapConfig.width, size.height - mapConfig.heightOffset))
    layerRight:setRotation(-mapConfig.angle)

    mapConfig.leftTopPos = cc.p(layerLeft:getPosition())
    mapConfig.rightTopPos = cc.p(layerRight:getPosition())
    mapConfig.lineArray = {}
    table.insert(mapConfig.lineArray, {
        pos = mapConfig.leftTopPos,
        angle = mapConfig.angle
    })

    self.m_mapConfig = mapConfig
    self.m_ctrl:setMapConfig(mapConfig)

    local temp = self.m_ctrl:getSidePos(mapConfig.bottom_y)
    mapConfig.leftPos = temp.leftPos
    mapConfig.rightPos = temp.rightPos
    self.ui.m_leftPos:setPosition(temp.leftPos)
    self.ui.m_rightPos:setPosition(temp.rightPos)
end

function PaoKuGameView:onClickFAQ()
    self:showEditView(function(str)
        self.m_ctrl:setLevelStr(str)
    end)
end

function PaoKuGameView:showEditView(callback)
    local view = Drequire("game.paoku.View.PaoKuEditLevelView"):create(self, callback)
    PopupViewController:addPopupView(view)
end

-- 辅助

function PaoKuGameView:createAnimation(fileName, jsonName)
    --添加界面效果以及动画
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local atlas = rootPath .. fileName
    local json = rootPath .. "skinparticle/" .. jsonName
    
    if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
         local animationObj = IFSkeletonAnimation:call("create", json, atlas)       
        if animationObj then         
            return animationObj
        end
    end
    return nil
end

return PaoKuGameView