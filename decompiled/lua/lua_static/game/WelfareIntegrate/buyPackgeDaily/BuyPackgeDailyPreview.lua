-- @Author:fenghaibin 
-- @Date: 2019-12-25
-- @Description: 日进斗金奖励预览

local BuyPackgeDailyPreview = class("BuyPackgeDailyPreview", PopupBaseView)

function BuyPackgeDailyPreview:create(data)
    local view = BuyPackgeDailyPreview.new()
    Drequire("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyPreview_ui"):create(view, 0)
    if view:initView(data) then 
    	return view 
    end
end

function BuyPackgeDailyPreview:initView(data)
    self.m_data = data
    -- utils.dump( self.m_data, "BuyPackgeDailyPreview:initView" )
    self:registerTouchFuncs()
    local tv = tolua.cast(self.ui.m_contentTable, "cc.TableView")
    tv:unregisterScriptHandler(cc.TABLECELL_SIZE_AT_INDEX)
    tv:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(view, idx) end, cc.TABLECELL_SIZE_AT_INDEX)  

    if self.m_data then 
        self.ui:setTableViewDataSource("m_contentTable", self.m_data)
    end    
    return true
end

function BuyPackgeDailyPreview:onClickBtnClose( )
    PopupViewController:call("removePopupView", self)
end

function BuyPackgeDailyPreview:cellSizeForTable(tab, idx)
    local index = idx + 1

    local width, height = 535, 150
    local rwdData = LiBaoController.getInstance():getGoldExchangeItemById(self.m_data[index].exchangeId)
    if not table.isNilOrEmpty( rwdData ) then
        local p_arr = string.splitNSep( rwdData.item, "|" )
        local rewardNum = #p_arr
        local raw_num = math.ceil( rewardNum / 5 - 1 )
        height = height + 100 * raw_num
    end
    return width, height
    -- return 535, 250
end

function BuyPackgeDailyPreview:tableCellAtIndex(tab, idx)
    local index = idx + 1

    local width, height = 535, 150
    local rwdData = LiBaoController.getInstance():getGoldExchangeItemById(self.m_data[index].exchangeId)
    if not table.isNilOrEmpty( rwdData ) then
        local p_arr = string.splitNSep( rwdData.item, "|" )
        local rewardNum = #p_arr
        local raw_num = math.ceil( rewardNum / 5 - 1 )
        height = height + 100 * raw_num
    end

    local cell = Drequire("game.WelfareIntegrate.buyPackgeDaily.BuyPackgeDailyPreviewCell"):create(idx,{width=width, height=height})
    cell:refreshCell(self.m_data[index], idx)
    return cell
end

function BuyPackgeDailyPreview:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_bg, x, y) then
        self.touchType = 1
    end
    return true
end

function BuyPackgeDailyPreview:onTouchMoved(x, y)

end

function BuyPackgeDailyPreview:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_bg, x, y)==false then
        PopupViewController:call("removePopupView", self)
    end
end

return BuyPackgeDailyPreview