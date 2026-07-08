-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-25 19:14:03

--[[
    描述:pageview 的左右切页按钮
]]

local pageViewArrow = class("pageViewArrow")
utils.pageViewArrow = pageViewArrow

-- tableView : need a pageview instance

function pageViewArrow:ctor( tableView,arrow_arr )
    self.m_tableView = tableView
    self.m_arrow_arr = arrow_arr

    local old_func = self.m_tableView.tableCellShow
    self.m_tableView.tableCellShow = function ( tblView,newIndex )
        old_func(tblView,newIndex)
        
        self.m_curShowIndex = newIndex
        self:refreshBtns()
    end

    for i,v in ipairs(arrow_arr) do
        v:addHandleOfControlEvent(utils.handler( self, self.onBtnClick, i ), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    end

    self.m_curShowIndex = self.m_tableView.curShowCellIndex
    self:refreshBtns()
end

function pageViewArrow:onBtnClick( idx )
    local curShowIndex = self.m_tableView.curShowCellIndex

    local newIndex = math.numInRange(curShowIndex + (idx == 2 and 1 or -1),0,self.m_tableView._cellNum - 1)

    if self.m_curShowIndex == newIndex then
        return
    end
    self.m_curShowIndex = newIndex
    self.m_tableView:moveNextCell(newIndex)
    self:refreshBtns()
end

function pageViewArrow:refreshBtns(  )
    local curIdx = self.m_curShowIndex
    self.m_arrow_arr[1]:setVisible( curIdx ~= 0 )
    self.m_arrow_arr[2]:setVisible( curIdx ~= self.m_tableView._cellNum - 1 )
end

return pageViewArrow