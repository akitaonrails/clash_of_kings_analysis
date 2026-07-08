-- local superClass = Drequire('game.DressIntroduction.CommonInfoViewNew')
-- local FactionInfoView = class('FactionInfoView', superClass)

-- function FactionInfoView:create(params)
--     local view = FactionInfoView.new()
--     Drequire("game.NewWorld.FactionInfoView_ui"):create(view)
--     if view:initView(params) then
--         return view
--     end
--     return ret
-- end


-- function FactionInfoView:initView(params)
    
--     local paramsData = {}
--     paramsData.size = CCSize(550,500)
--     local group = {
--         data = "54062003|54062004|54062005"
--     }
--     local tableView =   Drequire("game.common.PicDesTableView"):new(group,nil)
--     self.ui.m_contentNode1:addChild(tableView)
--     return true
-- end
-- function FactionInfoView:onCloseButtonClick()
    
--     PopupViewController:call("removePopupView", self)
-- end

-- local FactionInfoView = class('FactionInfoView', function()
--     return PopupBaseView:create()
-- end)

local PicDesTableView = Drequire("game.common.PicDesTableView")

local FactionInfoView = class("FactionInfoView", PopupBaseView)
local TournamentControllerInst  = TournamentControllerInst

function FactionInfoView:create(params)
    local view = FactionInfoView.new()
    CCLoadSprite:call("loadDynamicResourceByName", "clash_instructions")
    CCLoadSprite:call("loadDynamicResourceByName", "clash_instructions2")
    Drequire("game.NewWorld.FactionInfoViewNew_ui"):create(view)
    if view:initView(1) then
        return view
    end
    return view
end

function FactionInfoView:initView(switchIdx)
    switchIdx = switchIdx or 1
    -- TournamentControllerInst:setInracingView(self)

    -- local reward = GlobalData:call("getCachedRewardData", "45049971")
    -- self.m_rewardData = arrayToLuaTable(reward)
	self:setTitleName(getLang("52660451"))
    self.m_contentRoots = {}

    local contentNodes = {}
	local content_key = "m_content"
	for i=1,3 do
		table.insert(contentNodes,self.ui[content_key .. i])
		-- CCCommonUtilsForLua:call("adaptIphoneX", self.ui[content_key .. i], NODEPOS_X.CENTER)
	end
	self.m_contentRootParent = contentNodes

    local siwthUis = {}
	local names_spr = {"m_grey","m_highspr"}
	for i=1,3 do
		assert(self.ui[names_spr[1] .. i])
		assert(self.ui[names_spr[2] .. i])
		table.insert(siwthUis,{self.ui[names_spr[1] .. i],self.ui[names_spr[2] .. i]})
	end
	
	local touchClass = Drequire("utils.switchGroup")
	self.m_touchGroup = touchClass.create(siwthUis, handler(self, self.toggleIdx), switchIdx)

    self:registerTouchFuncs()

    return true
end

function FactionInfoView:toggleIdx( switchIdx )
    for i,v in ipairs(self.m_contentRootParent) do
		v:setVisible(switchIdx == i)
	end

    self.tapIndex = switchIdx
    local content_node = self.m_contentRoots[switchIdx]
    if not content_node then
        self.sourceData ={}
        self.recodeData ={}
        self.showData ={}
        local xmldata = CCCommonUtilsForLua:getGroupByKey("clash_kingdom_faction_info")
        -- local xmldata = luaXmlController:getGroupByKey('luaxml_dress_attribute_new_tttt')
        local xmlTable = {}
        for _,v in pairs(xmldata or {}) do
            table.insert(xmlTable, v)
        end
        table.sort(xmlTable, function(a, b)
            return atoi(a.id) < atoi(b.id)
        end)

        local temp_id = switchIdx .. ""
        for _,v in ipairs(xmlTable) do
            if v.tap == temp_id then
                table.insert(self.sourceData,{pic = v.pic, isLong = true})
                table.insert(self.recodeData,{title = v.title, type1 = v.id, open = 0})
            end
        end
        
        for _,v in ipairs(self.recodeData) do
            table.insert(self.showData, v)
        end

        local str = self:getTableViewString(switchIdx)
        self.ui:setTableViewDataSource(str, self.showData)
        self.m_contentRoots[switchIdx] = self.ui[str]

        if not self.m_tap then
            self.m_tap = {}
        end
        self.m_tap[switchIdx] = {
            sourceData = self.sourceData,
            recodeData = self.recodeData,
            showData = self.showData
        }
    else
        self.sourceData = self.m_tap[switchIdx].sourceData
        self.recodeData = self.m_tap[switchIdx].recodeData
        self.showData = self.m_tap[switchIdx].showData
    end
end

function FactionInfoView:getTableViewString(switchIdx)
    return "m_pTableView" .. switchIdx
end

function FactionInfoView:onTouchBegan( x, y )
	return self.m_touchGroup:onTouchBegan(x,y)
end

function FactionInfoView:onTouchMoved( x, y )
end

function FactionInfoView:onTouchEnded( x, y )
	self.m_touchGroup:onTouchEnded(x,y)
end

function FactionInfoView:tableCellTouched(tab, cell)
    --实现打开逻辑的同时顺便改变箭头方向
   if cell.info.open == 1 then
       self:refreshView(cell.info.type1, 0)
   elseif cell.info.open == 0 then
       --打开一个词条的状态
       self:refreshView(cell.info.type1, 1)
   end
end

function FactionInfoView:refreshView(id, open)
    local height = self:getTotalCellHeight()
    self.showData = {}
    local tempK = nil
    for k=1, #self.recodeData do
        local vRecord = self.recodeData[k]
        vRecord.open = 0
        if vRecord.type1 == id and open == 1 then
            tempK = k
            vRecord.open = 1
            local vSource = self.sourceData[k]
            table.insert(self.showData, vRecord)
            table.insert(self.showData, vSource)
        else
            table.insert(self.showData, vRecord)
        end
    end
    self.m_tap[self.tapIndex].showData = self.showData
    local str = self:getTableViewString(self.tapIndex)
    local offset = self.ui[str]:getContentOffset()
    self.ui:setTableViewDataSource(str, self.showData)
    local height2 = self:getTotalCellHeight()
    offset.y = offset.y - (height2 - height)
    self.ui[str]:setContentOffset(offset)
end

function FactionInfoView:getTotalCellHeight()
    local height = 0
    if self.showData then
        for k=1, #self.showData do
            if self.showData[k].m_cellHeight then
                height = height + self.showData[k].m_cellHeight
            end
        end
    end
    return height
end

function FactionInfoView:cellSizeForTable(table, idx)
    if idx >= #self.showData then
        return 0,0
    end
    local msgHeight = self:getContentHeight(self.showData[idx+1])
    self.showData[idx+1].m_cellHeight = msgHeight
    return self:getContentSize().with, msgHeight
end

function FactionInfoView:getContentHeight(data, idx)
    if data.cellSize then
        return data.cellSize.height
    end
    if not data.isLong then
        local str = data.title
        testText = cc.LabelTTF:create("","Helvetica",18)
        testText:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        testText:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
        testText:setDimensions(cc.size(500,0))
        testText:setAnchorPoint(ccp(0,1))
        testText:setString(getLang(str))
        -- data.cellSize = cc.size(0, testText:getContentSize().height + 40)
        data.cellSize = cc.size(0, 60)
    else
        local group = {
            data = data.pic,
            size = cc.size(self:getContentSize().width, 10000),
            cellSize = cc.size(self:getContentSize().width, 64)
        }
        local tableView = PicDesTableView:new(group, self.m_rewardData)
        data.cellSize = tableView:getContentSize()
    end
    return data.cellSize.height
end

-- function FactionInfoView:closeSelf(  )
-- 	PopupViewController:call("removePopupView", self)
-- end

return FactionInfoView