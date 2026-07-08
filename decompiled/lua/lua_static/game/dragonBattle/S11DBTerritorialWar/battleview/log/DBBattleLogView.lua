--[[********************************************************************************************
 ***                                        COK - 巨龙领土战                                   ***
 ***********************************************************************************************
 *                                                                                             *
 *                                           战斗日志面板                                        *
 *                                                                                             *
 *---------------------------------------------------------------------------------------------*
 *                                                                                             *
 * - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - ]]

local DBBattleLogView = class("DBBattleLogView", Drequire("game.UIComponent.CommonTouchScaleNode"))

 --[[********************************************************************************************
 * create -- 创建视图                                                                            *
 *           这个面板按照 CommonTouchScaleNode 界面左侧按钮的方式实现                                *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogView.create(nodeSize, contentSize)
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
    local view = DBBattleLogView.new(nodeSize)
    view:initView(true, nodeSize)
	return view
end

--[[********************************************************************************************
* isOpenInBattleField -- 判断当前是否在战场地图                                                   *
*                                                                                             *
*=============================================================================================]]
function DBBattleLogView:isOpenInBattleField()
    local isOpen = false
    local serverType = PlayerInfoController:getServerType()
    if serverType == ServerType.SERVER_DRAGON_BATTLE_TERRITORIAL_WAR then
        isOpen = true
    end
    return isOpen
end

--[[********************************************************************************************
* onSceneChanged -- 场景变化时调用                                                               *
*                                                                                             *
*=============================================================================================]]
function DBBattleLogView:onSceneChanged(sceneId)
    self:setVisible(false)
    if sceneId == SCENE_ID_WORLD and self:isOpenInBattleField() then
        self:setVisible(true)
        local prepareEndTime = GlobalData:call("shared"):getProperty("dbPrepareEndTime") / 1000
        DBTerritorialWarController.getInstance():showSeedTimeBar( math.ceil(prepareEndTime) )
    end
end

 --[[********************************************************************************************
 * initView -- 初始化试图                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogView:initView(isOpen, nodeSize)

    local offsetX = nodeSize.width / -2
    self.offsetX  = offsetX

    -- 基础节点 该节点负责放置初关闭按钮意外的所有内容 --
    self.con = cc.Node:create()
    self:addChild( self.con )

    -- 背景层，用于拦截鼠标事件 ---
    self.touchLayer = cc.LayerColor:create(cc.c4b(0xff, 0x00, 0x00, 0x00), 302, 443)
    -- self.touchLayer:setPositionY(-100)
    self.touchLayer:setPositionX(offsetX)
    self.con:addChild(self.touchLayer)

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

    -- 背景 --
    CCLoadSprite:call("loadDynamicResourceByName", "territorialwar_face")
    local bg = CCLoadSprite:call("createScale9Sprite", "log_bg.png");
    bg:setContentSize(cc.size(302, 443))
    bg:setAnchorPoint(ccp(0,0))
    bg:setPositionX(offsetX)
    self.con:addChild( bg )

    -- 标题 --
    -- 52525465=战场日志
    local title = cc.Label:createWithSystemFont(getLang("52525465"), "Helvetica", 16, cc.size(0.0,0))   
    title:setColor(cc.c3b(255, 255, 255))
    title:setAnchorPoint(ccp(0.5,0.5))
    title:setPosition( cc.p(140 + offsetX, 400) )
    self.con:addChild(title)

    -- 列表 --
    self.m_tableView = CCTableView:create(cc.size(290, 330))
    self.m_tableView:setPositionX(offsetX)
    self.m_tableView:setPositionY(30)
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	-- self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.con:addChild(self.m_tableView)

    -- 关闭/展开 按钮 --
    self.btn = self:createButton("", function()
        if self.con:isVisible() then 
            self:closePanel()
        else
            self:openPanel()
        end
    end)
    self:addChild( self.btn )

    self.btnIcon = CCLoadSprite:call("createSprite", "log_btn_icon.png");
    self.btnIcon:setAnchorPoint(ccp(0.5,0.5))
    self.btnIcon:setPosition( ccp(41, 55) )
    self.btn:addChild( self.btnIcon )

    -- 拉取数据 --
    -- self:updateData()
    if DBTerritorialWarController and self:isOpenInBattleField() then
        DBTerritorialWarController.getInstance():reqAllBuildLog()
    end

    -- 添加监听 --
    registerScriptObserver(self, self.updateData, "DBTerritorialWarLogUpdate")

    --处理下生命周期回调，只处理exit，为了关闭监听
    local function onNodeEvent(event)
        if event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    -- 处理isOpen --
    if isOpen then 
        self:openPanel()
    else
        self:closePanel()
    end

    registerScriptObserver(self, self.pausePanel,  "MSG_DBBATTLE_LOG_VIEW_PAUSE" )
    registerScriptObserver(self, self.resumePanel, "MSG_DBBATTLE_LOG_VIEW_RESUME")
end

 --[[********************************************************************************************
 * openPanel -- 打开面板                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogView:openPanel()
    self.btn:setPositionX(270 + self.offsetX)
    self.con:setPositionX(0)
    self.con:setVisible(true)
    self.btnIcon:setScaleX(1)
end

 --[[********************************************************************************************
 * closePanel -- 关闭面板                                                                        *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogView:closePanel()
    self.btn:setPositionX(self.offsetX - 30)
    self.con:setPositionX(-1000)
    self.con:setVisible(false)
    self.btnIcon:setScaleX(-1)
end

 --[[********************************************************************************************
 * pausePanel -- 暂停面板，和关闭面板相同，但会记录暂停前面板状态                                       *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogView:pausePanel()
    self.tempState = self.con:isVisible()
    if self.tempState then 
        self:closePanel()
    end
end

 --[[********************************************************************************************
 * resumePanel -- 恢复面板，根据暂停面板时记录的面板状态，恢复到暂停前的状态                              *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogView:resumePanel()
    if self.tempState and self.con:isVisible() == false then 
        self.tempState = nil
        self:openPanel()
    end
end

--[[********************************************************************************************
* updateData -- 更新最新的消息数据 并刷新列表                                                      *
*                                                                                             *
*=============================================================================================]]
function DBBattleLogView:updateData()
    if DBTerritorialWarController then 
        self.data = DBTerritorialWarController.getInstance().logCtl:getAllMsg()
        self.m_tableView:reloadData()
    end
end

 --[[********************************************************************************************
 * createButton -- 创建按钮                                                                      *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogView:createButton(title, func)
    local btn = cc.ControlButton:create(title, "Helvetica", 18)
	btn:setPreferredSize(cc.size(82, 96))
	btn:setAnchorPoint(cc.p(0, 0.5))
    btn:setPositionX( self.offsetX )
    btn:setPositionY( 221 )
	CCCommonUtilsForLua:call("setButtonSprite", btn, "log_btn_bg.png")

	local function onSure( ... )
        if func then
            func()
        end
	end
	btn:addHandleOfControlEvent(onSure, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
	return btn
end

 --[[********************************************************************************************
 * onExit -- 关闭当前监听                                                                        *
 *                                                                                             *
 *=============================================================================================]]
 function DBBattleLogView:onExit()
    dump("退出了")
    unregisterScriptObserver(self, "DBTerritorialWarLogUpdate")
    unregisterScriptObserver(self, "MSG_DBBATTLE_LOG_VIEW_PAUSE")
    unregisterScriptObserver(self, "MSG_DBBATTLE_LOG_VIEW_RESUME")
 end

 --[[********************************************************************************************
 * cellSizeForTable -- tableView                                                               *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogView:cellSizeForTable(tab, idx)
    return 280, 50
end

 --[[********************************************************************************************
 * numberOfCellsInTableView -- tableView                                                       *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogView:numberOfCellsInTableView(tab)
    return #self.data
end

 --[[********************************************************************************************
 * tableCellAtIndex -- tableView                                                               *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogView:tableCellAtIndex(tab, idx)
    if idx >= table.getn(self.data) then return end
    
    local cell = tab:dequeueCell()
    if not cell then
        cell = Drequire("game.dragonBattle.S11DBTerritorialWar.battleview.log.DBBattleLogCell"):create()
    end
    cell:refreshCell(self.data[idx + 1], idx)
    return cell
end

 --[[********************************************************************************************
 * onTouchBegan -- 背景层触摸拦截                                                                *
 *                                                                                             *
 *=============================================================================================]]
function DBBattleLogView:onTouchBegan(x, y)
    if PopupViewController:call("getCurrViewCount") > 0 then
        return false
    end

    if self:isVisible() and self.con:isVisible() and touchInside(self.touchLayer, x, y) then
        
        return true
    end
    return false
end

function DBBattleLogView:onTouchMoved(x, y)
end

function DBBattleLogView:onTouchEnded(x, y)
end

return DBBattleLogView