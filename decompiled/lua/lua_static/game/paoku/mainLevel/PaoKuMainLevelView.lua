local PaoKuMainLevelView = class("PaoKuMainLevelView", PopupBaseView)
local PaoKuController = require("game.paoku.PaoKuController").getInstance()

function PaoKuMainLevelView:create()
    PaoKuController:loadPaoKuResByName("PaoKuMain1")
    PaoKuController:loadPaoKuResByName("PaoKuMain2")
    PaoKuController:loadPaoKuResByName("PaoKuGame_face")

    CCLoadSprite:call("doResourceByCommonIndex", 2, true)

    local view = PaoKuMainLevelView.new()
    Drequire("game.paoku.mainLevel.PaoKuMainLevelView_ui"):create(view, 0)

	if view:initView() == false then
		return nil
	end
  	return view
end

function PaoKuMainLevelView:onEnter()
    registerScriptObserver(self, self.refreshGuide, "Msg_x_run_ParkourGame")
    registerScriptObserver(self, self.checkRandomRed, "PaoKuMainLevelView_checkRandomRed")

    self:refreshCellNode()
    self:checkRandomRed()
end

function PaoKuMainLevelView:onExit()
    unregisterScriptObserver(self, "Msg_x_run_ParkourGame")
    unregisterScriptObserver(self, "PaoKuMainLevelView_checkRandomRed")
end

function PaoKuMainLevelView:checkRandomRed()
    if not self.ui.m_randomBtn:isVisible() then return end

    local randomData = PaoKuController:getRandomGameData()
    if randomData then
        local bRed = tonumber(randomData.winTime) < tonumber(randomData.time)
        self.ui.m_randomRed:setVisible(bRed)
    else
        local function cb()
            CCSafeNotificationCenter:postNotification("PaoKuMainLevelView_checkRandomRed")
        end
        
        PaoKuController:reqData("ParkourGame_1", cb)
    end
end

function PaoKuMainLevelView:refreshCellNode()
    local curLevel = self.m_curLevel
    local nextLevel = tonumber(self.m_data.curLevel)

    if self.m_cellNodeList and self.m_cellNodeList[curLevel] then
        self.m_cellNodeList[curLevel]:refreshData()
    end
    if self.m_cellNodeList and self.m_cellNodeList[nextLevel] and curLevel ~= nextLevel then
        self.m_cellNodeList[nextLevel]:refreshData()
    end
    if curLevel ~= nextLevel then
        self.m_curLevel = nextLevel
    end

    self:refreshBtn()

    local type = luaXmlController:getPropByIdGroup("luaxml_parkour_level_main", self.m_data.curId, "type")
    if type ~= self.m_type then -- 切换地图
        self.m_type = type
        self:refreshView()
    end
end

function PaoKuMainLevelView:refreshGuide()
    
end

function PaoKuMainLevelView:initView()
    self:setTitleName(getLang("52803093"))

    self.ui.m_viewList:removeAllChildren()
	self.m_scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_viewList:getContentSize()
    self.m_scrollView:setViewSize(viewSize)
    self.m_scrollView:ignoreAnchorPointForPosition(true)
    self.m_scrollView:setPosition(cc.p(0,0))
    self.m_scrollView:setScale(1.0)
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_scrollView:setBounceable(false)
    self.ui.m_viewList:addChild(self.m_scrollView)

    self.m_data = PaoKuController:getMainData()
    self.m_curLevel = self.m_data.curLevel

    self.ui.m_randomBtn:setVisible(CCCommonUtilsForLua:isFunOpenByKey("parkour_game_activity"))

    if CCCommonUtilsForLua:isFunOpenByKey("new_player_guide_2026_feature") then
        LuaScriptGuideController:getInstance():push("54073572")
    end

    self.m_type = luaXmlController:getPropByIdGroup("luaxml_parkour_level_main", self.m_data.curId, "type")
    self:refreshView()

end


function PaoKuMainLevelView:refreshView()
    local configArr = PaoKuController:getMainLevelConfigByType(self.m_type)
    self.m_dataList = {}
    for i = 1, #configArr, 10 do
        local chunk = {}
        for j = i, math.min(i + 9, #configArr) do
            table.insert(chunk, configArr[j])
        end
        table.insert(self.m_dataList, chunk)
    end

    self.m_scrollView:getContainer():removeAllChildren()

    local height = #self.m_dataList * 1336
    local viewSize = self.ui.m_viewList:getContentSize()
    if height < viewSize.height then
        height = viewSize.height
    end

    self.m_scrollView:setContentSize(cc.size(640, height))
    self.m_cellList = {}
    self.m_cellNodeList = {}
    for i = 1, #self.m_dataList do
        local cell = Drequire("game.paoku.mainLevel.PaoKuMainLevelCell"):create()
        cell:refreshCell(self.m_dataList[i], self.m_cellNodeList)
        cell:setPosition(0, 1336 * (i - 1))
        self.m_scrollView:addChild(cell)
        self.m_cellList[i] = cell
        cell:setLocalZOrder(100 - i)
    end

    local curLevel = tonumber(self.m_data.curLevel)
    self:gotoLevel(curLevel)
end

function PaoKuMainLevelView:refreshBtn()
    local curId = self.m_data.curId
    local bReward = self.m_data.bReward
    if not string.isNilOrEmpty(curId) and bReward == false then
        self.ui.m_attackBtn:setEnabled(true)
    else
        self.ui.m_attackBtn:setEnabled(false)
    end

    local canAttack = PaoKuController:checkMainCurLevelCanAttack()
    if not canAttack then
        self.ui.m_attackBtn:setEnabled(false)
    end
end

function PaoKuMainLevelView:gotoLevel(level)
    local nodeIndex = level % 10
    if nodeIndex == 0 then nodeIndex = 10 end

    local cellIndex = math.floor((level - 1) / 10) % 2 + 1
    local cell = self.m_cellList[cellIndex]

    local nodePosY = cell.m_cellPos[nodeIndex]

    local cellHeight = 1336

    local contentHeight = self.m_scrollView:getContentSize().height
    local viewHeight = self.ui.m_viewList:getContentSize().height

    local cellY = (cellIndex - 1) * cellHeight

    local targetY = cellY + nodePosY - viewHeight / 2

    targetY = math.max(0, math.min(contentHeight - viewHeight, targetY))
        
    self.m_scrollView:setContentOffset(cc.p(0, -targetY))
end

function PaoKuMainLevelView:onClickAttack()
    local type = luaXmlController:getPropByIdGroup("luaxml_parkour_level_main", self.m_data.curId, "type")
    if type ~= self.m_type then -- 切换地图
        self.m_type = type
        self:refreshView()
        return
    end

    local levelId = luaXmlController:getPropByIdGroup("luaxml_parkour_level_main", self.m_data.curId, "base_id")
    local fileName = PaoKuController:getLevelById(levelId)
    if string.isNilOrEmpty(fileName) then
        fileName = "111"
    end

    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/" .. fileName .. ".json"
    local json = "Spine/Paoku/"..fileName..".json"
    if not cc.FileUtils:getInstance():isFileExist(rootPath) and not cc.FileUtils:getInstance():isFileExist(json) then
        fileName = "111"
    end 

    PaoKuController:setGameActivityId("ParkourGame_3")
    PaoKuController:playGameWithFileName(fileName)

    self.ui.m_attackBtn:setEnabled(false)
end

function PaoKuMainLevelView:onClickRandom()
    PaoKuController:playGame("ParkourGame_1")
end

return PaoKuMainLevelView
