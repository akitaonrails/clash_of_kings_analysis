-- 天空之境-选择英雄龙
local TheHeavensSelectView = class("TheHeavensSelectView", PopupBaseView)

function TheHeavensSelectView:create(m_type, selectId, posIdx, selectIds, unlockNum, m_extraIds)
    local view = TheHeavensSelectView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"TheHeavensSelectView.ccbi",0,nil,true,{'onClickBtnTab',
        'onCloseBtnClick', 'onClickConfirm'
    })
    if view:initView(m_type, selectId, posIdx, selectIds, unlockNum, m_extraIds) then
        return view
    end
end

--tabIndex: 页签序号
--isFormation: 是否编队
--isDeadMarch: 是否领主死斗
--ignoreState: 是否忽略英雄/龙/阵法的出征防守状态
function TheHeavensSelectView:initView(m_type, selectId, posIdx, selectIds, unlockNum, m_extraIds)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero")
    CCLoadSprite:call("loadDynamicResourceByName", "dragonCave")
    registerTouchHandler(self)
    
    self.m_type = m_type
    self.m_extraIds = m_extraIds or {}
    self.m_tabIndex = -1
    self.m_ignoreState = true--ignoreState
    self.m_isFormation = false--isFormation
    self.unlockNum = unlockNum
    self.m_dragonData = {}
    self.m_heroIdData = {}
    self.formId = selectId
    self.curSelectedIds = selectIds
    self.m_selectedTbl = string.isNilOrEmpty(selectIds) and {} or string.split(selectIds, ";")
    self.curSelectedTbl = string.isNilOrEmpty(selectIds) and {} or string.split(selectIds, ";")
    self.m_posIdx = posIdx
    for subtype = 0, 3 do
        local idx = subtype+1
        local sprSubType = CCLoadSprite:createSprite(HERO_SUBTYPE[idx])
        if sprSubType then
            sprSubType:setScale(0.5)
            self.ui["m_tabIcon"..idx]:addChild(sprSubType)
        end
    end
    self.ui.m_tabLabelAll:setString(getLang("108522"))
    self.ui.m_tabLabelCombat:setString(getLang("128000"))
    self.ui.m_tabLabelDev:setString(getLang("128001"))
    self.ui.m_tabLabelSupport:setString(getLang("128002"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, getLang("105260"))  

    self.ui.m_tabsNode:setVisible(false)-- 隐藏页签
    if m_type == SOILDERTYPE.DRAGON then
        self.ui.m_titleLabel:setString(getLang("169040"))

        local dragons = DragonController:call("getDragonVector")
        local m_dragonData = {}
        local preSelectedDragon = {}
        for index, value in ipairs(dragons) do
            local preSelectedOne = table.find(self.m_selectedTbl, function (itemId)
                local dragonBaseId = value:call("getBaseId")
                return itemId == dragonBaseId
            end)
            if preSelectedOne then
                table.insert(preSelectedDragon, value)
            else
                if (self.m_ignoreState or value:call("getInMarch") == false ) and value:call("getObtain") and value:call("getState") == DragonState.Normal then
                    table.insert(m_dragonData, value)
                end
            end
        end
        if table.isNilOrEmpty(m_dragonData) then
            LuaController:flyHint("", "", getLang("52691125"))
            return false
        end
        -- 根据龙的属性进行排序 优先级:升阶>等级>亲密度
        table.sort(m_dragonData,function (v1,v2)
            return self:sortDragonByType(v1,v2)
        end)
        -- 已选排前面-龙
        for index, value in ipairs(preSelectedDragon) do
            table.insert(m_dragonData,index,value)
        end
        self.m_dragonData = m_dragonData
    elseif m_type == SOILDERTYPE.HERO then
        self.ui.m_titleLabel:setString(getLang("169041"))
    end
    local contentSize = self.ui.m_infoList:getContentSize()
    self.m_tableView = require("game.utility.TableViewMultiCol").new(contentSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)

    local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end
    self.m_tableView:setDelegate(delegate)
    self.ui.m_infoList:addChild(self.m_tableView)

    local descStr = getLang("52027214")
    -- 选英雄时打开指定页签
    if m_type == SOILDERTYPE.HERO then
        self:refreshTabAndList(0)--tabIndex
        LuaScriptGuideController:getInstance():addUI("SkyExplore_Hero_item_Confirm", self.ui.m_btnConfirm)
    else
        descStr = getLang("52691129")
        self.m_tableView:reloadData()
    end
    self:setDesc(self.ui.m_descContent, descStr)
    self:updBottom(true)
    return true
end

-- 状态（空闲>驻守）> 已升阶 > 等级 >亲密度; type=1:等级，type=2:亲密度 type=3:战斗力 type=4升阶
function TheHeavensSelectView:sortDragonByType(v1,v2)
    local flagV1 = v1:call("getUseFlag")
    local flagV2 = v2:call("getUseFlag")
    if flagV1 ~= flagV2 then
        return flagV1 < flagV2
    elseif v1:call("getGrade") ~= v2:call("getGrade") then
        return v1:call("getGrade")  > v2:call("getGrade") 
    elseif v1:call("getLevel") ~= v2:call("getLevel") then
        return v1:call("getLevel") > v2:call("getLevel")
    else
        return v1:call("getIntimacy") > v2:call("getIntimacy")
    end
end

local gridRowNum = 3
function TheHeavensSelectView:gridAtIndex(tab, idx)
    local data = self.m_type == SOILDERTYPE.DRAGON and self.m_dragonData or self.m_heroIdData
	if (idx >= #data) then return end
	local cell = tab:dequeueGrid()
	local data = data[idx + 1]
    if not cell then
       cell = Drequire("game.TheHeavens.TheHeavensSelectCell"):create()
    end
    local info = data
    if self.m_type == SOILDERTYPE.DRAGON then
    else
        info = HeroManager.getHeroInfoById(data)
    end
    cell:refreshCell(info, idx, self.m_type, self.m_ignoreState, self.curSelectedTbl, self.m_isFormation)
	return cell
end

function TheHeavensSelectView:numberOfCellsInTableView(tab)
    local cellNum = self.m_type == SOILDERTYPE.DRAGON and #self.m_dragonData or #self.m_heroIdData
	return math.floor(cellNum /gridRowNum + (cellNum % gridRowNum == 0 and 0 or 1))
end

function TheHeavensSelectView:numberOfGridsInCell(tab)
	return gridRowNum
end

function TheHeavensSelectView:gridSizeForTable(tab)
    return 160, 200
end

function TheHeavensSelectView:onClickBtnTab(pSender, event) 
    local tag = pSender:getTag()
    self:refreshTabAndList(tag)
end

function TheHeavensSelectView:refreshTabAndList(tabIndex) 
    if self.m_tabIndex == tabIndex then 
        return 
    end
    self.m_tabIndex = tabIndex
    -- 设置页签状态
    self.ui.m_tabAll:setEnabled(tabIndex ~= HERO_TAB_TYPE.HERO_TAB_ALL)
    self.ui.m_tabCombat:setEnabled(tabIndex ~= HERO_TAB_TYPE.HERO_TAB_COMBAT)
    self.ui.m_tabDev:setEnabled(tabIndex ~= HERO_TAB_TYPE.HERO_TAB_DEV)
    self.ui.m_tabSupport:setEnabled(tabIndex ~= HERO_TAB_TYPE.HERO_TAB_SUPPORT)
       
    -- 刷新列表数据
    local arr = {}
    if self.m_ignoreState then
        arr = arrayToLuaTable(getAllSortedAndObtainedHeroId())
    else
        arr = arrayToLuaTable(getCanMarchHeroId())
    end

    local m_heroIdData = {}
    for index, heroId in ipairs(arr) do
        local heroInfo = HeroManager.getHeroInfoById(heroId)
        local preSelectedHero,idx = table.find(self.m_selectedTbl, function (itemId)
            return itemId == heroId
        end)
      
        if heroInfo ~= nil and (not self.m_extraIds[heroId] and not preSelectedHero) then
            -- 如果是全部页签或者英雄没有subtype属性，全部添加
            if tabIndex == HERO_TAB_TYPE.HERO_TAB_ALL or heroInfo["subtype"]==nil then
                table.insert(m_heroIdData, heroId)
            else -- 其他页签添加
                local subtype = atoi(heroInfo.subtype)
                if subtype == tabIndex then
                    table.insert(m_heroIdData, heroId)
                end
            end
        end
    end
    
    -- 排序
    if #m_heroIdData>0 then
        table.sort(m_heroIdData ,function (itemId1,itemId2)
            local hero1Info = HeroManager.getHeroInfoById(itemId1)
            local hero2Info = HeroManager.getHeroInfoById(itemId2)
            local hero1Lv = tonumber(hero1Info["level"]) or 1
            local hero2Lv = tonumber(hero2Info["level"]) or 1
            if hero1Lv == hero2Lv then
                return tonumber(hero1Info["subtype"]) < tonumber(hero2Info["subtype"])
            end
            return hero1Lv > hero2Lv
        end)
    end
    -- 已选排前面-英雄
    for index, value in ipairs(self.m_selectedTbl) do
        local heroInfo = HeroManager.getHeroInfoById(value)
        if tabIndex == HERO_TAB_TYPE.HERO_TAB_ALL or heroInfo["subtype"]==nil or atoi(heroInfo.subtype) == tabIndex then
            table.insert(m_heroIdData,index,value)
        end
    end
    self.m_heroIdData = m_heroIdData

    self.m_tableView:reloadData()
end

function TheHeavensSelectView:setDesc(infoList, content)
	infoList:removeAllChildren()
    local ContentLabel = cc.Label:createWithSystemFont(content, "Helvetica", 20, cc.size(0.0,0))
    ContentLabel:setPosition(cc.p(0,0))
    ContentLabel:setAnchorPoint(cc.p(0, 0))
    ContentLabel:setColor(cc.c3b(184,172,132))
    ContentLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    ContentLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    ContentLabel:setDimensions(infoList:getContentSize().width, 0)

	local scrollView = cc.ScrollView:create()
	if scrollView ~= nil then
		scrollView:setViewSize(infoList:getContentSize())
		scrollView:setPosition(cc.p(0,0))
		scrollView:setScale(1.0)
		scrollView:ignoreAnchorPointForPosition(true)
		scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
		infoList:addChild(scrollView);
		local mainNode = cc.Node:create()
		scrollView:addChild(mainNode)
		mainNode:addChild(ContentLabel)
		mainNode:setPosition(cc.p(0, 0))
		local contentSize = ContentLabel:getContentSize()
		scrollView:setContentSize(contentSize)
		scrollView:setContentOffset(CCPoint(0, infoList:getContentSize().height - contentSize.height))
		local viewSize = scrollView:getViewSize()
		scrollView:setTouchEnabled(contentSize.height > viewSize.height)
	end
end

function TheHeavensSelectView:onClickConfirm()
    if table.isNilOrEmpty(self.curSelectedTbl) then return end
    
    local dict = CCDictionary:create()
    local selectedInfoStr = self:getSelectedInfoStr()
    dict:setObject(CCString:create(selectedInfoStr), "selectedInfoStr")
    dict:setObject(CCInteger:create(self.m_type), "type")
    CCSafeNotificationCenter:postNotification("MsgTheHeavensSelectHeroorDragon", dict)

    PopupViewController:call("removePopupView", self)
end

function TheHeavensSelectView:onCloseBtnClick()
    PopupViewController:call("removePopupView", self)
end

function TheHeavensSelectView:onEnter()
    registerScriptObserver(self, self.setSelectId, "MsgTheHeavensSelectCell")
end

function TheHeavensSelectView:onExit()
    unregisterScriptObserver(self, "MsgTheHeavensSelectCell")
end

function TheHeavensSelectView:onTouchBegan(x, y)
	if not isTouchInside(self.ui.m_touchNode, x, y) then
		self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
		return true
	end

	return false
end

function TheHeavensSelectView:onTouchEnded(x, y)
	if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
	if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
	self:call("closeSelf")
end

function TheHeavensSelectView:updBottom(isInit)
    local count = #self.curSelectedTbl
    local desc = self.m_type == SOILDERTYPE.DRAGON and getLang("52645211") or getLang("52645210")
    local str = string.format("%s%d/%d",desc,count,self.unlockNum)
    self.ui.m_lbDesc:setString(str)
    self.ui.m_btnConfirm:setEnabled(not isInit)
end

function TheHeavensSelectView:getSelectedInfoStr()
    local selectedInfoStr = ""
    for index, value in ipairs(self.curSelectedTbl or {}) do
        local str = string.isNilOrEmpty(selectedInfoStr) and "" or "|"
        local one = string.format("%s%d;%d",str,index,value)
        selectedInfoStr = selectedInfoStr .. one
    end
    return selectedInfoStr
end

function TheHeavensSelectView:setSelectId(dict)
    local tbl = dictToLuaTable(dict)
    if not tbl.id then return end
    
    local isCancelSel = false
    if tbl.isSelected then
        if #self.curSelectedTbl >= self.unlockNum then
            return
        end
        table.insert(self.curSelectedTbl, tbl.id)
    else
        for k,v in pairs(self.curSelectedTbl) do 
            if v == tbl.id then 
                table.remove(self.curSelectedTbl, k)  
                isCancelSel = true
            end
        end
    end
    if not (tbl.isSelected or isCancelSel) then
        return
    end
    self:updBottom()
    local offset = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    self.m_tableView:setContentOffset(offset)
end

return TheHeavensSelectView
