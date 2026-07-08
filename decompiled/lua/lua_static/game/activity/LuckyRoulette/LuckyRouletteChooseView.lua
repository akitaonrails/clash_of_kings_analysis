-- @Author:fenghaibin 
-- @Date: 2020-03-04
-- @Description: 幸运轮盘奖品选择页面
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LuckyRouletteChooseView = class("LuckyRouletteChooseView", PopupBaseView)

function LuckyRouletteChooseView:create(data, switchId, callback)
	local view = LuckyRouletteChooseView.new()
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(view,"LuckyRouletteChooseView.ccbi",0,viewSize,true,
    	{"onRateHelp","onClickBtnClose","onComfrimBtn"})

	if view:initView(data, switchId, callback) then 
    	return view 
    end
end

function LuckyRouletteChooseView:onCleanup( )
    self.m_selectEvent:remove(self.refreshSelect,self)
end

function LuckyRouletteChooseView:closeSelf(  )
	PopupViewController:call("removePopupView", self)
end

function LuckyRouletteChooseView:initView(data, switchId, callback)
	self.m_curData = data
	self.callback = callback

	self.m_selectEvent = utils.getEventClass():new()
	self.m_selectEvent:add(self.refreshSelect,self)
	local _,idx = table.find(data,function(cur)
		return cur.id == switchId
	end)
    self.selectIdx = idx and idx - 1 or 0

	self:initTableView()

	self:setTableViewDataSource("m_contentTable", data)

	self.ui.m_titleTxt:setString(getLang( "9461335" )) 	--9461335=请选择一个心仪奖品
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_comfirmBtn, getLang( "105260" ))	-- 105260=确认

	self:registerTouchFuncs()

    return true
end

function LuckyRouletteChooseView:onTouchBegan( x,y )
	if not isTouchInside(self.ui.m_sprBg,x,y) then
		return true
	end
	return false
end

function LuckyRouletteChooseView:onTouchMoved(x, y)

end

function LuckyRouletteChooseView:onTouchEnded( x,y )
	if not isTouchInside(self.ui.m_sprBg,x,y) then
		self:closeSelf()
	end
end

function LuckyRouletteChooseView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.LuckyRoulette.LuckyRouletteChooseCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
		4, "LuckyRouletteChooseCell")

	local tv = tolua.cast(self.ui.m_contentTable, "cc.TableView")
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
    tv:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(view, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
end

function LuckyRouletteChooseView:tableCellAtIndex(tab, idx)
    local index = idx + 1
    local cell = Drequire("game.activity.LuckyRoulette.LuckyRouletteChooseCell"):create(self.m_selectEvent)

    local function selectCb(itemId)
        return self.selectIdx == tonumber(itemId)
    end

    cell:refreshCell(self.m_curData[index], idx, selectCb)
    return cell
end

function LuckyRouletteChooseView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function LuckyRouletteChooseView:refreshSelect(tbl)
    self.selectIdx = tonumber(tbl.index)
end

function LuckyRouletteChooseView:onClickBtnClose( pSender )
	self:closeSelf()
end

function LuckyRouletteChooseView:onComfrimBtn( )
	if self.callback then
		local sId = self.m_curData[self.selectIdx+1].id
		self.callback(sId)
	end
	self:closeSelf()
end

return LuckyRouletteChooseView