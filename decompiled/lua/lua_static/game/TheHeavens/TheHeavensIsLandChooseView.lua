-- 天空之境-岛屿选择
local TheHeavensIsLandChooseView = class("TheHeavensIsLandChooseView", PopupBaseView)

function TheHeavensIsLandChooseView:create(fromIslandId)
    local view = TheHeavensIsLandChooseView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"TheHeavensIsLandChooseView.ccbi",1,nil,true,{'onClickBtnTab','onClickLandInfo',"onClickBtnBack"})
    if view:initView(fromIslandId) then
        return view
    end
end

function TheHeavensIsLandChooseView:initView(fromIslandId)
    CCLoadSprite:call("loadDynamicResourceByName", "TheHeavensChooseIsland1_face")
    CCLoadSprite:call("loadDynamicResourceByName", "TheHeavensChooseIsland2_face")
    self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
    self.m_fromIslandId = fromIslandId 
    self.m_tabIndex = -1

    self.m_data = self.thCtrl:getSkyIslandChoose() or {}
    if #self.m_data == 0 then return end

    self.curData = {}
    local groupList = {}
    for key, value in pairs(self.m_data) do
        local newKey = tonumber(key) or 1
        if newKey >2 then
            groupList[#groupList + 1] = newKey
        else
            CCCommonUtilsForLua:setButtonTitle(self.ui['m_tabBtn'..key], getLang(value.name))  
        end
    end
    self.groupList = groupList
  
    self.ui.m_titleTxt:setString(getLang('52645212'))
    self.ui.m_tabBtn2:setVisible(#self.m_data>1)
    self.ui.m_tabBtn3:setVisible(#self.groupList>0)
    self.ui.m_tabBtn4:setVisible(#self.groupList>0)
    self.ui.m_tabBtn4:setEnabled(#self.groupList>1)
    local defaultIdx = self:getDefaultTabIdx()
    local tabListIdx =  defaultIdx>2 and defaultIdx or nil
    local curIdx = defaultIdx>3 and 3 or defaultIdx
    self:onClickBtn(curIdx,tabListIdx)
    
    return true
end

------------------------------------ 右上tablist部分逻辑 Start ------------------------------------
-- 点击右上的分页显示
local itemTabCell = class("itemTabCell", function()
    return CCTableViewCell:new()
end)
local itemTabCellSize = cc.size(260, 80)
function itemTabCell:create(param)
    self:setContentSize(itemTabCellSize)
    local bg = CCLoadSprite:call("createSprite","Common666_butten_cheng2.png")
    self:addChild(bg)
    bg:setPosition(cc.p(itemTabCellSize.width*0.5, itemTabCellSize.height * 0.5))
    local bgSize = bg:getContentSize()
    bg:setScaleX((itemTabCellSize.width - 15)/ bgSize.width)
    bg:setScaleY((itemTabCellSize.height - 4) / bgSize.height)
    bg:setVisible(false)
    self.m_bg = bg

    local bg2 = CCLoadSprite:call("createSprite","Common666_butten_lan2.png")
    self:addChild(bg2)
    bg2:setPosition(cc.p(itemTabCellSize.width*0.5, itemTabCellSize.height * 0.5))
    local bgSize = bg:getContentSize()
    bg2:setScaleX((itemTabCellSize.width - 15)/ bgSize.width)
    bg2:setScaleY((itemTabCellSize.height - 4) / bgSize.height)
    bg2:setVisible(false)
    self.m_bg2 = bg2

    local name = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(0.0,0))
    name:setColor(cc.c3b(251, 235, 187))
    self.m_name = name
    self:addChild(name)
    name:setPosition(cc.p(itemTabCellSize.width*0.5, itemTabCellSize.height*0.5))

    self:refresh(param)
    return self
end

function itemTabCell:refresh(param)
    self.m_key = param.itemData
    self.m_curIndex = param.curIndex
    self.m_name:setString(getLang(param.name))
    if self.m_curIndex == self.m_key then
        self.m_bg:setVisible(true)
        self.m_bg2:setVisible(false)
        self.m_name:setColor(cc.c3b(251, 235, 187))
    else
        self.m_bg:setVisible(false)
        self.m_bg2:setVisible(true)
        self.m_name:setColor(cc.c3b(190, 192, 195))
    end
end

function TheHeavensIsLandChooseView:initTabListData()
    if not self.m_tabListTableView then
        local height = itemTabCellSize.height * #self.groupList
        if height > 520 then
            height = 520
        end
        local listViewSize = cc.size(itemTabCellSize.width, height)
        self.ui.m_TabListNode:setContentSize(listViewSize)
        local cellSize = cc.size(itemTabCellSize.width, height+10)
        self.ui.m_TabListBg:setPreferredSize(cellSize)
        self.ui.m_TabListBg:setPositionY(height + 5)
        self.ui.m_TabListBlock:setPreferredSize(cellSize)
        self.ui.m_TabListBlock:setPositionY(height + 5)

        local function getTabListData(index)
            local orderIdx = self.groupList[index+1]
            local v = self.m_data[orderIdx]
            local tabListData = {
                itemData = orderIdx,
                index = index + 1,
                curIndex = self.m_showIndex,
                name = v.name
            }
            return tabListData
        end

        local function createFunc(index)
            return itemTabCell.new():create(getTabListData(index))
        end

        local function refreshFunc(cell, index)
            cell:refresh(getTabListData(index))
        end

        local function touchFunc(cell)
            if self.m_tabIndex ~= 3 or cell.m_key ~= self.m_showIndex then
                -- 切换显示
                self:onClickBtn(3, cell.m_key)
            end
        end

        local function cellSizeFunc(view, index)
            return itemTabCellSize
        end

        self.m_tabListTableView = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellNum     = #self.groupList,
            cellSize    = itemTabCellSize,
            cellSizeFunc = cellSizeFunc,
            touchFunc = touchFunc,
        })

        self.ui.m_TabListNode:addChild(self.m_tabListTableView)
    else
        self.m_tabListTableView:resetListByNumChange(#self.groupList)
    end
end
------------------------------------ 右上tablist部分逻辑 Ended ------------------------------------

function TheHeavensIsLandChooseView:refreshTabView(tabIndex) 
    self.m_tabIndex = tabIndex
    local curData = self.m_data[tabIndex] or {}
    if tabIndex == 3 then
        curData = self.m_data[self.m_showIndex] or {}
    end
    
    local isLandsChildTable = self.ui.m_landNodes:getChildren()
    for j = 1,#isLandsChildTable do
        isLandsChildTable[j]:setVisible(false)
    end
    for index, value in ipairs(curData.islandTbl or {}) do
        local landId = value.island_id
        local landCfg = self.thCtrl:getLandCfgById(landId)
        if landCfg then
            local tagNum = index+1000
            local cellNode = self.ui.m_landNodes:getChildByTag(tagNum)
            if not cellNode then
                cellNode = Drequire("game.TheHeavens.TheHeavensIsLandChooseNode"):create(index)
                cellNode:setTag(tagNum)
                self.ui.m_landNodes:addChild(cellNode)
            end
            if not string.isNilOrEmpty(value.posPara) then
                local posArr = string.split(value.posPara,",") 
                if posArr and #posArr>1 then
                    local nodeSize = cellNode:getContentSize()
                    cellNode:setPosition(cc.p(-nodeSize.width*0.5+tonumber(posArr[1]),-nodeSize.height*0.5+tonumber(posArr[2])))
                end
            end
            cellNode:refreshNode(landCfg, value.timeCfg)
            cellNode:setVisible(true)
        end
    end

    if not table.isNilOrEmpty(curData) then
        local bgframe = CCLoadSprite:call("getSF", curData.sky_map .. ".png" )
        if bgframe then
            self.ui.m_BgSpr:setSpriteFrame(bgframe)
        end
    end
    self.curData = curData
    self.ui.m_landNodes:setVisible(true)
end

function TheHeavensIsLandChooseView:getDefaultTabIdx() 
    local idx = 1
    for key, value in pairs(self.m_data) do
        local one = string.isNilOrEmpty(value.island_id) and nil or string.find(value.island_id, self.m_fromIslandId)
        if one then
            idx = key
            break
        end
    end
    return idx
end

function TheHeavensIsLandChooseView:onClickBtnTab(pSender, event) 
    local tag = pSender:getTag()
    if tag == 4 then--更多
        if table.isNilOrEmpty(self.groupList) then
            return
        end
        if not self.ui.m_TabListNode:isVisible() then
            self.ui.m_TabListNode:setVisible(true)
            if self.m_tableView then
                self.m_tableView:setTableTouchEnabled(false)
            end
            self:initTabListData()
        else
            self.ui.m_TabListNode:setVisible(false)
            if self.m_tableView then
                self.m_tableView:setTableTouchEnabled(true)
            end
        end
    elseif tag == 3 then
        self:onClickBtn(tag,self.m_showIndex or self.groupList[1])
    else
        self:onClickBtn(tag)
    end
end

function TheHeavensIsLandChooseView:onClickBtn(index, tabListIndex)
    self.ui.m_TabListNode:setVisible(false)
    for i = 1, 3 do
        self.ui["m_tabBtn"..i]:setEnabled(i ~= index)
    end
    self.m_selectTabIndex = index

    local showIndex = index --当前第三项显示的内容
    if index == 3 then
        showIndex = tabListIndex
        self.m_showIndex = showIndex
    else
        self.m_showIndex = self.m_showIndex or self.groupList[1]
    end
    -- 页签3
    if #self.groupList>0 then
        local value3 = self.m_data[self.m_showIndex]
        CCCommonUtilsForLua:setButtonTitle(self.ui["m_tabBtn3"], getLang(value3.name))  
    end
    self:refreshTabView(index)
end

function TheHeavensIsLandChooseView:onClickLandInfo(pSender, event) 
    local tag = pSender:getTag()
    local curLandId = ""
    for index, value in ipairs(self.curData.islandTbl or {}) do
        if tag == index then
            curLandId = value.island_id
        end
    end
    if curLandId == "" then return end
    local view = Drequire("game.TheHeavens.TheHeavensIslandDetailView"):create({islandId=curLandId})
    PopupViewController:addPopupView(view)
end

function TheHeavensIsLandChooseView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function TheHeavensIsLandChooseView:goLevelUp()
	local view = Drequire("game.TheHeavens.TheHeavensLevelUpView"):create("levelup")
    PopupViewController:addPopupView(view)
end

function TheHeavensIsLandChooseView:onEnter()
	registerScriptObserver(self, self.onClickBtnBack, "MsgTheHeavensChooseIslandCommand") 
    registerScriptObserver(self, self.goLevelUp, "MsgTheHeavensChooseGoLevelUp") 
end

function TheHeavensIsLandChooseView:onExit()
	unregisterScriptObserver(self, "MsgTheHeavensChooseIslandCommand")
    unregisterScriptObserver(self, "MsgTheHeavensChooseGoLevelUp")
end

return TheHeavensIsLandChooseView
