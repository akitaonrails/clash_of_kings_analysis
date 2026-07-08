-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能进阶选择页面
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
local DragonSkillAdvancedSubSelect = class("DragonSkillAdvancedSubSelect", PopupBaseView)
--搜索
local s_show_search_will = false
local s_show_search_now = false
local s_search_clicked = false
local s_search_height = 68
function DragonSkillAdvancedSubSelect:ctor(params)
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillAdvancedSubSelect.ccbi",0,viewSize,true,
	{"onClickBtnClose","onComfrimBtn","onClickSearch"})
    self:registerTouchFuncs()
	self:initView(params)
end

function DragonSkillAdvancedSubSelect:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedMgr").getInstance()
    end
    return self.m_mgrIns
end

function DragonSkillAdvancedSubSelect:resetData()
    self.m_hadInit = nil
	self.m_curSelectIdx = nil
	self.ui.m_comfirmBtn:setEnabled(false)
end

function DragonSkillAdvancedSubSelect:initView(params)
	self:resetData()
	self.m_selectEvent = utils.getEventClass():new()
	self.m_selectEvent:add(self.refreshSelect,self)
	self:initTableView()
	self:initSearchNode()
	self.ui.m_titleTxt:setString(getLang( "190055" ))
	self.ui.m_noDataLabel:setString(getLang( "119025" ))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_comfirmBtn, getLang( "105260" ))	-- 105260=确认
	self.m_data = params
	self:refreshView()
end

function DragonSkillAdvancedSubSelect:refreshView()
	local params = self.m_data
	local materialQLTbl = params.advancedData.materialQLTbl
	local selfSkillId = params.selfSkillId
	local limitQuality = atoi(materialQLTbl[1])
	local limitLevel = atoi(materialQLTbl[2])
	local limitAdvancedLevel = tonumber(params.advancedData.advanced_level) or 0
	local data = self:getMgrIns():getAdvancedMaterialDragonSkill(selfSkillId, limitQuality, limitLevel, limitAdvancedLevel)
	if not table.isNilOrEmpty(data) then
		table.sort(data, function(a,b)
			local a_subtype = atoi(luaXmlController:getPropByIdGroup("dragon_skill", a.itemId, "subtype"))
			local b_subtype = atoi(luaXmlController:getPropByIdGroup("dragon_skill", b.itemId, "subtype"))
			if a.strenLevel ~= b.strenLevel then
				return a.strenLevel < b.strenLevel
			elseif a.level ~= b.level then
				return a.level < b.level
			elseif a_subtype ~= b_subtype then
				if a_subtype == 2 or b_subtype == 2 then
					return a_subtype == 2
				else
					return a_subtype > b_subtype
				end
			elseif a.itemId ~= b.itemId then
				return a.itemId < b.itemId
			else
				return a.skillId < b.skillId
			end
		end)

		self.ui.m_noDataLabel:setVisible(false)

		if params.curSelectSkillId and not self.m_hadInit then
			local info,idx = table.find(data, function(cur)
				return cur.skillId == params.curSelectSkillId
			end)
			if info then
				self.m_curSelectIdx = idx - 1
			end
			self.ui.m_comfirmBtn:setEnabled(self.m_curSelectIdx ~= nil)
		end
		local cellData = {}
		for k,v in ipairs(data) do
			if v.level >= atoi(materialQLTbl[2]) then
				local skillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(v.skillId))
				if skillInfo and string.find(skillInfo:call("getName"), self.m_searchName) ~= nil then
					table.insert(cellData, {
						skillData = v,
						pareIns = self,
					})
				end
			end
		end
		self.m_curData = cellData
		self:refreshTableView()
	end
end

function DragonSkillAdvancedSubSelect:initSearchNode()
	self.m_searchName = ""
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
    clearBtn:setPosition(380, 30)
    clearBtn:addHandleOfControlEvent(function ( pSender )
        self:onClickClear(pSender)
    end, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)

    self.ui.m_searchNode:addChild(clearBtn)

    self.viewSize = self.ui.m_contentTable:getViewSize()
end

function DragonSkillAdvancedSubSelect:scrollViewDidScroll(view)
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

function DragonSkillAdvancedSubSelect:showSearchNode(view)
    self.ui.m_searchNode:setScale(1.0)

    local newSize = cc.size(self.viewSize.width, self.viewSize.height - s_search_height)
    view:setViewSize(newSize)
    view:updateInset()

    s_show_search_now = true
end

function DragonSkillAdvancedSubSelect:hideSearchNode(view)
    local scale = cc.ScaleTo:create(0.05, 0.0)
    self.ui.m_searchNode:stopAllActions()
    self.ui.m_searchNode:runAction(scale)

    view:setViewSize(self.viewSize)
    view:updateInset()

    local minOffset = view:minContainerOffset()
    view:getContainer():setPosition(minOffset)

    s_show_search_now = false
end

function DragonSkillAdvancedSubSelect:onClickSearch()
    s_search_clicked = true
    self.m_searchName = self.m_editBox:call("getText")
    self:resetData()
    self:refreshView()
end

function DragonSkillAdvancedSubSelect:onClickClear()
    self.m_searchName = ""
    self.m_editBox:call("setText", "")
end

function DragonSkillAdvancedSubSelect:refreshTableView()
    local offset = self.ui.m_contentTable:getContentOffset()
	self:setTableViewDataSource("m_contentTable", self.m_curData)
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        self.ui.m_contentTable:setContentOffset(offset)
    end
end

function DragonSkillAdvancedSubSelect:onCleanup()
	if self.m_selectEvent then
    	self.m_selectEvent:remove(self.refreshSelect,self)
	end
end

function DragonSkillAdvancedSubSelect:refreshSelect(tbl)
	if table.isNilOrEmpty(tbl) then
		self.m_curSelectIdx = nil
		self.ui.m_comfirmBtn:setEnabled(false)
	else
		self.m_curSelectIdx = tonumber(tbl.index)
		self.ui.m_comfirmBtn:setEnabled(true)
	end
	self:refreshTableView()
end

function DragonSkillAdvancedSubSelect:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_sprBg,x,y) then
		return true
	end
	return false
end

function DragonSkillAdvancedSubSelect:onTouchMoved(x, y)
end

function DragonSkillAdvancedSubSelect:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_sprBg,x,y) then
		self:closeSelf()
	end
end

function DragonSkillAdvancedSubSelect:initTableView()
	TableViewSmoker:createView(self.ui, "m_contentTable", 
	"game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedSubSelectCell", 
	cc.SCROLLVIEW_DIRECTION_VERTICAL, 4, "DragonSkillAdvancedSubSelectCell")

	local tv = tolua.cast(self.ui.m_contentTable, "cc.TableView")
	tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
	tv:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(view, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
end

function DragonSkillAdvancedSubSelect:tableCellAtIndex(tab, idx)
	if table.isNilOrEmpty(self.m_curData) then
		return
	end

	local index = idx + 1
	local cell = Drequire("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedSubSelectCell"):create(self.m_selectEvent)

	local function selectCb(itemId)
		return self.m_curSelectIdx and self.m_curSelectIdx == tonumber(itemId)
	end

	cell:refreshCell(self.m_curData[index], idx, selectCb)
	return cell
end

function DragonSkillAdvancedSubSelect:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function DragonSkillAdvancedSubSelect:onClickBtnClose( pSender )
	self:closeSelf()
end

function DragonSkillAdvancedSubSelect:onComfrimBtn( )
	if not table.isNilOrEmpty(self.m_curData) then
		local function doChoose(  )
			local selectSkillId = self.m_curData[self.m_curSelectIdx+1].skillData.skillId
			self:getMgrIns():getEvent('confirmChooseDragonSkill'):emit({skillId = selectSkillId})
			self:closeSelf()
		end
		if self.m_curData[self.m_curSelectIdx+1].skillData.isLock == 1 then
			local warningTips = getLang('52512333')
			YesNoDialog:call("showYesNoFun", warningTips, cc.CallFunc:create(doChoose), getLang("confirm"), nil, getLang("cancel_btn_label"))
		else
			doChoose()
		end
	else
		self:closeSelf()
	end
end

function DragonSkillAdvancedSubSelect:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function DragonSkillAdvancedSubSelect:onEnter()
    registerScriptObserver(self, self.refreshView, "dragonSkill_refresh_view")
end

function DragonSkillAdvancedSubSelect:onExit()
    unregisterScriptObserver(self, "dragonSkill_refresh_view")
end

return DragonSkillAdvancedSubSelect