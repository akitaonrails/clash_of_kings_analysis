-- @Author:fenghaibin 
-- @Date: 2022-04-14
-- @Description: 新龙背包页面view
local DragonBagNewView = class("DragonBagNewView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local DSAdvanceMgrIns = require("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedMgr").getInstance()
--搜索
local s_show_search_will = false
local s_show_search_now = false
local s_search_clicked = false
local s_search_height = 68
local CELL_NUM = 4
local DragonBagFilterType = 
{
    All_tType = 1,          --1  全部道具
    SkillGoods_tType  = 2,  --2  龙技能道具
	Goods_tType = 3,        --3  普通道具
	Friend_tType = 4,       --4  友好度道具
	Switch_tType = 5,       --5  常用 or 隐藏
}

function DragonBagNewView:create(jumpIdx)
    local view = DragonBagNewView.new(jumpIdx)
    return view
end
function DragonBagNewView:ctor(jumpIdx)
    CCLoadSprite:call("loadDynamicResourceByName", "DragonSkill_face")
    utils.getExtendClass( "Template_ui" ):create(self,"DragonBagNewView.ccbi",0,nil,true,{
    'onClickBtn1','onClickBtn2','onClickBtn3','onClickBtn4','onClickFilterBtn','onSwitchClicked',
    'onCommonClicked','onHideClicked','onClickSearch','onClickCoin','onBtnRedAll'
    })
	self:initView(jumpIdx)
end

function DragonBagNewView:initView(jumpIdx)
    self.shopMgr = require("game.NewDragon.DragonBag.DragonBagShopController").getInstance()
    self.redCommond = self.shopMgr:getRedCommod()
    self.redQuery = self.shopMgr:getRedQuery()
    self.ui.m_redDotSelectNode:setVisible(self.redQuery:checkOpen())
    self.m_searchName = ""
    self.ui.m_switchBtn:setVisible(true)
    self.m_switchFilter = 1     --1:常用，2:隐藏
    self.ui.m_userDefNode:setVisible(false)
    local picFrame = utils.getSafeSpriteFrame( "longjineng_wupin_changyong.png", "ICON_gengduo1.png" )
    if picFrame then
        self.ui.m_userDefSpr:setSpriteFrame(picFrame)
    end
    ToolController:call("getUserClassifyTools")
    self.m_selectEvent = utils.getEventClass():new()
	self.m_selectEvent:add(self.refreshSelect,self)
    gNotifierCenter:listen(self.shopMgr:getRedChangeEvent(), self.refreshRedDot, self)
    self:initStaticTxt()
    self.m_switchNames = self:isShopOpen() and { getLang('104901'), getLang('104900')} or { getLang('104901'), ''}
    self:initTableView()
    self:initSearchNode()
    self:resetData()
    local function isCanJump(jumpIdx)
        if jumpIdx == 2 and not self:isShopOpen() then
           return false
        end
        return true
    end
    self.curSwitchIdx = isCanJump(jumpIdx) and jumpIdx or 1
    self:setSwitch()
    self:addCoinInfo()

    self:chooseFilter(1)
    self:refreshRedDot()
end

function DragonBagNewView:initSearchNode()
    self.ui.m_searchNode:setScale(0)

    local editSize = self.ui.m_editNode:getContentSize()
    self.m_editBox = InputFieldMultiLine:call("create", editSize, "BG_danse04.png", 24)
    self.m_editBox:call("setAddH", 5)
    self.m_editBox:call("setMaxChars", 68)
    self.m_editBox:call("setLineNumber", 1)  
    self.m_editBox:call("setMoveFlag", true)
    self.m_editBox:call("setcalCharLen", true)
    self.m_editBox:call("setOnlySingleLine", true)
    self.m_editBox:call("setPlaceHolder", getLang("52376241"))

    local editNode = tolua.cast(self.m_editBox, "cc.Node")
    if editNode then
        editNode:setPosition(ccp(0, 0))
        editNode:setAnchorPoint(ccp(0, 0))
        self.ui.m_editNode:addChild(editNode)
    end

    tolua.cast(self.m_editBox, "InputFieldMultiLine")

    local clearBtn = CCControlButton:create(CCLoadSprite:call("createScale9Sprite", "ICON_chahao.png"))
    clearBtn:setPreferredSize(cc.size(42, 44))
    clearBtn:setPosition(434, 32)
    clearBtn:addHandleOfControlEvent(function ( pSender )
        self:onClickClear(pSender)
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    self.ui.m_searchNode:addChild(clearBtn)
  
    self.viewSize = self:getContentTable():getViewSize()

    if self:isNostalgicDragon() then 
        self.ui.m_searchNode:setPositionY(self.ui.m_pNode87:getPositionY())
    end 
end

function DragonBagNewView:initStaticTxt()
    local staticTextArr = {
        {self.ui.m_tabLabel1, getLang('169855')},
        {self.ui.m_tabLabel2, getLang('164820')},
        {self.ui.m_tabLabel3, getLang('102160')},
        {self.ui.m_tabLabel4, getLang('164325')},
        {self.ui.m_filterLabel, getLang('664018')},
        {self.ui.m_commonLabel, getLang('664018')},
        {self.ui.m_hideLabel, getLang('664019')},
        {self.ui.m_redDotDes, getLang('52512711')},
	}
    
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
    local buttonTextArr = {
        {self.ui.m_confirmBtn, getLang('confirm')},
        {self.ui.m_btnAllResolve, getLang('119052')},
        {self.ui.m_searchBtn, getLang("106227")},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end

function DragonBagNewView:setSwitch(  )
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = self.m_switchNames
		local sw = 640
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({btn_names=names,
			size_cfg={sw,70,bw},fc_cfg={cc.c3b(236, 220, 170),22},parKey="DragonBagNewView",initIdx=self.curSwitchIdx},handler(self,self.toggleIdx))
		self.ui.m_switchroot:addChild(touchGroup)
        if not self:isShopOpen() then
            self.ui.m_lockSpr:setVisible(true)
            self.ui.m_shopTxt:setString(getLang('104900'))
            touchGroup.m_btns[2]:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "BTN_yeqian02.png"), CCControlStateDisabled)
            touchGroup.m_btns[2]:setEnabled(false)
        end
        self.m_touchGroup = touchGroup
        --touchGroup:highLight(1)
	end
end

function DragonBagNewView:addCoinInfo(  )
    local iconStr = CCCommonUtilsForLua:getPropByIdGroup("goods", self.shopMgr:getDragonCoinItemId(), "icon")..".png"
    local sf = utils.getSafeSpriteFrame(iconStr,"blankFrame.png")
    self.ui.m_sprCoin:setSpriteFrame(sf)
end

function DragonBagNewView:refreshCoinNum()
    local count = utils.getItemNum(self.shopMgr:getDragonCoinItemId())
    self.ui.m_lblCoinNum:setString(CC_ITOA_K(count))
end

function DragonBagNewView:toggleIdx( switchIdx )
	self.curSwitchIdx = switchIdx
	self:refreshView()
end

function DragonBagNewView:resetData()
    self.m_curSelectItemId = ""
    self.m_groupIdx = -1
    self.m_hadInitTableView = false
    self.base_offset_y = 0
end

function DragonBagNewView:onCleanup()
    if self.m_selectEvent then
        self.m_selectEvent:remove(self.refreshSelect,self)
    end
    ToolController:call("clearNewGoodsList")
    gNotifierCenter:ignoreScope(self)
end

function DragonBagNewView:refreshView()
    self:refreshCoinNum()
    self:getContentTable():setVisible(self.curSwitchIdx==1)
    self.ui.m_bagFilterNode:setVisible(self.curSwitchIdx==1 and  (not self:isNostalgicDragon()))
    self.ui.m_searchNode:setVisible(self.curSwitchIdx==1)
    self.ui.m_shopBase:setVisible(self.curSwitchIdx==2)
    if self.curSwitchIdx == 1 then
        local listData = DragonController:call("getDragonBagDataList")
        listData = self:parseFilterData(listData)
        local cellData = {}
        local findCurSelect = false
        if not table.isNilOrEmpty(listData) then
            local row_num = math.ceil(#listData/CELL_NUM)
            for row = 1, row_num do
                local groupData = {}
                local startIdx = (row - 1) * CELL_NUM
                for i = 1, CELL_NUM do
                    local dataIdx = startIdx + i
                    local tmpData = listData[dataIdx]
                    if tmpData then
                        if tostring(tmpData) == self.m_curSelectItemId then
                            findCurSelect = true
                        end
                        table.insert(groupData, tostring(tmpData))
                    else
                        table.insert(groupData, "-1")
                    end
                end
                table.insert(cellData, groupData)
            end
        end
        local group_num = #cellData
        if group_num < 10 then
            for idx = group_num + 1, 10 do
                cellData[idx] = {"-1","-1","-1","-1"}
            end
        end
        if not findCurSelect then
            self:resetData()
        end
        self.m_curData = cellData
        self:refreshTableView()
    end

    local shopViewSize = self.ui.m_shopBase:getContentSize()
    if not self.m_shopNode then
        local shopNode = Drequire("game.NewDragon.DragonBag.DragonBagShopView"):create(shopViewSize)
        self.ui.m_shopBase:addChild(shopNode)
        self.m_shopNode = shopNode
    end
end

function DragonBagNewView:parseFilterData(listData)
    local data = {}
    local xmlData = luaXmlController:getGroupByKey("dragon_skill")
    for _,itemId in ipairs(listData) do
        local tinfo = ToolController:call("getToolInfoForLua", itemId)
        if tinfo then
            local _type = tinfo:getProperty("type")
            local _type2 = tinfo:getProperty("type2")
            local _para4 = tinfo:getProperty("para4")
            local _para1 = tinfo:getProperty("para1")
            local _userClassifyType = tinfo:getProperty("userClassifyType")
            local _name = tinfo:call("getName")
            local nameFilter = true
            if s_search_clicked then
                nameFilter = string.find(_name, self.m_searchName)
            end
            if self.m_curFilterIdx == DragonBagFilterType.All_tType then
                if _userClassifyType ~= 2 and nameFilter then
                    table.insert(data, itemId)
                end
            elseif self.m_curFilterIdx == DragonBagFilterType.SkillGoods_tType then
                if _type == 40 and xmlData[tostring(_para1)] and itemId ~= 211316
                and _userClassifyType ~= 2 and nameFilter then
                    table.insert(data, itemId)
                end
            elseif self.m_curFilterIdx == DragonBagFilterType.Goods_tType then
                if not (_type == 40 and xmlData[tostring(_para1)] and itemId ~= 211316)
                and _userClassifyType ~= 2 and nameFilter then
                    table.insert(data, itemId)
                end
            elseif self.m_curFilterIdx == DragonBagFilterType.Friend_tType then
                if DSAdvanceMgrIns:checkIsDragonGift(tostring(itemId)) 
                and _userClassifyType ~= 2 and nameFilter then
                    table.insert(data, itemId)
                end
            elseif self.m_curFilterIdx == DragonBagFilterType.Switch_tType then
                if self.m_switchFilter == _userClassifyType and nameFilter then
                    table.insert(data, itemId)
                end
            end
        end
    end
    table.sort(data, function(a,b)
        local a_info = ToolController:call("getToolInfoForLua", a)
        local b_info = ToolController:call("getToolInfoForLua", b)
        local a_type = a_info:getProperty("userClassifyType")
        local b_type = b_info:getProperty("userClassifyType")
        local a_orderNum = a_info:getProperty("orderNum")
        local b_orderNum = b_info:getProperty("orderNum")
        if a_type ~= b_type then
            return a_type > b_type
        else
            return a_orderNum < b_orderNum
        end
    end)
    return data
end

function DragonBagNewView:onEnter()
    registerScriptObserver(self, self.refreshView, MSG_REFREASH_TOOL_DATA)
    self.ui.m_titleTxt:setString(getLang('102160'))
    UIComponent:call("showPopupView", 1)
    -- self:call("showCloseBtn", true)
    if not self.m_hadEnter then
        self.m_hadEnter = true
    else
        self:refreshView()
    end
end

function DragonBagNewView:onExit()
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
    self:call("showCloseBtn", false)
end

function DragonBagNewView:initTableView()

    if  not  self:isNostalgicDragon() then 
        TableViewSmoker:createView(self.ui, "m_contentTable", 
        "game.NewDragon.DragonBag.DragonBagNewCell", 
        cc.SCROLLVIEW_DIRECTION_VERTICAL, 5, "DragonBagNewCell")
        local tv = tolua.cast(self.ui.m_contentTable, "cc.TableView")
        tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
        tv:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(view, idx) end, cc.TABLECELL_SIZE_AT_INDEX)

    else
        TableViewSmoker:createView(self.ui, "m_contentTable1", 
        "game.NewDragon.DragonBag.DragonBagNewCell", 
        cc.SCROLLVIEW_DIRECTION_VERTICAL, 5, "DragonBagNewCell")
        local tv = tolua.cast(self.ui.m_contentTable1, "cc.TableView")
        tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
        tv:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(view, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    end 

	
end

function DragonBagNewView:tableCellAtIndex(tab, idx)
	if table.isNilOrEmpty(self.m_curData) then
		return
	end

	local lua_idx = idx + 1
	local cell = Drequire("game.NewDragon.DragonBag.DragonBagNewCell"):create(self.m_selectEvent)

	local function selectCb(itemId)
		return self.m_curSelectItemId == itemId
	end

	cell:refreshCell(self.m_curData[lua_idx], idx, selectCb)
	return cell
end

function DragonBagNewView:cellSizeForTable(tab, idx)
    if self.m_groupIdx == idx then
        return 640, 350
    end
    return 640, 120
end

function DragonBagNewView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function DragonBagNewView:refreshTableView()
    local offset = self:getContentTable():getContentOffset()

    if self:isNostalgicDragon() then
        self:setTableViewDataSource("m_contentTable1", self.m_curData)
    else
        self:setTableViewDataSource("m_contentTable", self.m_curData)
    end
    if not self.m_hadInitTableView then
        self.m_hadInitTableView = true
    else
        if self.base_offset_y ~= 0 then
            offset.y = offset.y - self.base_offset_y
            self.base_offset_y = 0
        end
        self:getContentTable():setContentOffset(offset)
    end
end
function DragonBagNewView:isNostalgicDragon()
    return CCCommonUtilsForLua:isFunOpenByKey('onNostalgicDragon')
end 


function DragonBagNewView:getContentTable()

  return  self:isNostalgicDragon() and self.ui.m_contentTable1 or self.ui.m_contentTable

end 
function DragonBagNewView:refreshSelect(tbl)
    if string.isNilOrEmpty(self.m_curSelectItemId) then
        self.base_offset_y = 230
    end
    self.m_curSelectItemId = tbl.itemId
    self.m_groupIdx = tbl.groupIdx
    self:refreshTableView()
end

function DragonBagNewView:onClickBtn1(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self:chooseFilter(DragonBagFilterType.All_tType)
end

function DragonBagNewView:onClickBtn2(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self:chooseFilter(DragonBagFilterType.SkillGoods_tType)
end

function DragonBagNewView:onClickBtn3(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self:chooseFilter(DragonBagFilterType.Goods_tType)
end

function DragonBagNewView:onClickBtn4(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self:chooseFilter(DragonBagFilterType.Friend_tType)
end

function DragonBagNewView:onClickFilterBtn(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self:chooseFilter(DragonBagFilterType.Switch_tType)
end

function DragonBagNewView:onSwitchClicked(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self.ui.m_userDefNode:setVisible(not self.ui.m_userDefNode:isVisible())
end

function DragonBagNewView:chooseFilter( filter_idx )
    if self.m_curFilterIdx == filter_idx then
        return
    end
    self.m_curFilterIdx = filter_idx
    self.ui.m_btnTab_1:setEnabled(filter_idx ~= 1)
    self.ui.m_btnTab_2:setEnabled(filter_idx ~= 2)
    self.ui.m_btnTab_3:setEnabled(filter_idx ~= 3)
    self.ui.m_btnTab_4:setEnabled(filter_idx ~= 4)
    self.ui.m_btnFilter:setEnabled(filter_idx ~= 5)
    self:resetData()
    self:refreshView()
end

function DragonBagNewView:onCommonClicked(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self.ui.m_userDefNode:setVisible(false)
    self.m_switchFilter = 1
    local picFrame = utils.getSafeSpriteFrame( "longjineng_wupin_changyong.png", "ICON_gengduo1.png" )
    if picFrame then
        self.ui.m_userDefSpr:setSpriteFrame(picFrame)
    end
    self.ui.m_filterLabel:setString(getLang('664018'))
    if self.m_curFilterIdx == DragonBagFilterType.Switch_tType then
        self:resetData()
        self:refreshView()
    end
end

function DragonBagNewView:onHideClicked(pSender, event)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    self.ui.m_userDefNode:setVisible(false)
    self.m_switchFilter = 2
    local picFrame = utils.getSafeSpriteFrame( "new_buttonyincang1.png", "ICON_gengduo1.png" )
    if picFrame then
        self.ui.m_userDefSpr:setSpriteFrame(picFrame)
    end
    self.ui.m_filterLabel:setString(getLang('664019'))
    if self.m_curFilterIdx == DragonBagFilterType.Switch_tType then
        self:resetData()
        self:refreshView()
    end
end

function DragonBagNewView:scrollViewDidScroll(view)
    local minOffset = view:minContainerOffset()
    local offset = view:getContentOffset()
    local sub = minOffset.y - offset.y
    sub = sub > 0 and sub or 0

    local scale = sub / s_search_height
    
    if sub > 0 and view:isDragging() then
        s_show_search_will = true

        if not s_show_search_now then
            local s = scale < 1 and scale or 1
            self.ui.m_searchNode:setScale(s)
        end
    end

    if s_show_search_will and (not view:isDragging()) and sub >= s_search_height then
        self:showSearchNode(view)
        s_show_search_will = false
    elseif s_show_search_will and (not view:isDragging()) and sub < s_search_height then
        s_show_search_now = false
        self.ui.m_searchNode:setScale(scale)
        if sub < 6 then
            self:hideSearchNode(view)
            s_show_search_will = false
        end
    end
end

function DragonBagNewView:showSearchNode(view)
    self.ui.m_searchNode:setScale(1.0)

    local newSize = cc.size(self.viewSize.width, self.viewSize.height - s_search_height)
    view:setViewSize(newSize)
    view:updateInset()

    s_show_search_now = true
end

function DragonBagNewView:hideSearchNode(view)
    local scale = cc.ScaleTo:create(0.05, 0.0)
    self.ui.m_searchNode:stopAllActions()
    self.ui.m_searchNode:runAction(scale)

    view:setViewSize(self.viewSize)
    view:updateInset()

    local minOffset = view:minContainerOffset()
    view:getContainer():setPosition(minOffset)

    s_show_search_now = false
end

function DragonBagNewView:onClickSearch()
    s_search_clicked = true
    self.m_searchName = self.m_editBox:call("getText")
    self:resetData()
    self:refreshView()
end

function DragonBagNewView:onClickClear()
    self.m_searchName = ""
    self.m_editBox:call("setText", "")
end

function DragonBagNewView:isShopOpen()
    return CCCommonUtilsForLua:isFunOpenByKey("dragon_store_mall")
end

function DragonBagNewView:onClickCoin()
    if isFunOpenByKey("onNostalgicDragon") then
        LuaController:flyHint("", "", getLang("52802775"))
    else 
        LuaController:flyHint("", "", getLang("52512709"))
    end 
  
end

function DragonBagNewView:refreshRedDot()
    local showRedDot = self.redQuery:checkHaveRedDots()
    if self.redDot then
        self.redDot:setVisible(showRedDot)
    elseif showRedDot and not self.redDot then
        self.redDot = utils.getExtendClass("redDot"):create()
        self.ui.m_redDotRoot:addChild(self.redDot)
    end
    self.ui.m_selectedIcon:setVisible(self.redQuery:getLocalShowAllRedDot())
end

function DragonBagNewView:onBtnRedAll(pSender)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    self.redCommond:setAllRedLocalShow()
end

return DragonBagNewView
