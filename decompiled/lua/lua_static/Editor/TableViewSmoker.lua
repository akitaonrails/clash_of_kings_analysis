--@author:MM
--@data:2017.02.21
--@desc:用来组装TableView，在Editor中可以预览，但是在Game中需要自己实现一些关键函数。

--pre
local Drequire = Drequire
local Dprint = Dprint
local EditorConfig = Drequire("Editor.EditorConfig")
local CustomUtility = Drequire("Editor.CustomUtility")
local type = type
local string = string
local cc = cc

--class
local TableViewSmoker = {}

function TableViewSmoker:createView(uiSelf, viewName, cellPath, direction, cellNumber, cellResName)
    -- Dprint("viewName/cellPath/cellNumber", viewName, cellPath, cellNumber) --"game.Sample.SampleCell"
    uiSelf.tvDict = uiSelf.tvDict or {}
    --cell
    -- local idx = string.find(cellPath, "%.[^%.]*$") --find last "." in cellPath
    -- local cellResName = string.sub(cellPath, idx + 1) .. EditorConfig.resSuffix --SampleCell_res
    local node = CustomUtility:LoadUi(cellResName) --SampleSubCell
    --tableview
    local fakeNode = uiSelf[viewName]
    local realTv = cc.TableView:create(fakeNode:getContentSize())
    realTv:setDirection(direction)
    realTv:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    fakeNode:getParent():addChild(realTv)
    realTv:setPosition(fakeNode:getPosition())
    fakeNode:removeFromParent()
    uiSelf[viewName] = realTv
    -- tolua.cast(uiSelf[viewName], "cc.TableView")
    local tvp = {
        ["owner"] = uiSelf.owner,
        ["entity"] = uiSelf[viewName],
        ["cellSize"] = node:getContentSize(),
        ["cellNumber"] = cellNumber,
        ["dataSource"] = nil,
        ["cellPath"] = cellPath, --"game.Sample.SampleCell"
    }
    uiSelf.tvDict[viewName] = tvp
    realTv._reloadOneMoreTime = false
    self:_setupTableView(tvp, uiSelf.owner)
end

function TableViewSmoker:createCell(path, idx, info)
    local filePath = path
    local CELL_LUA = Drequire(filePath)
    if CELL_LUA then
        local cell = CELL_LUA:create(idx, info)
        return cell
    else
        Dprint("TableViewSmoker:createCell error! filePath=", filePath)
    end
end

function TableViewSmoker:refreshCell(cell, info, idx, tab)
    cell:refreshCell(info, idx, tab)
end

function TableViewSmoker:_setupTableView(tvp, owner)
    local tableView = tvp.entity

    if owner and "function" == type(owner["scrollViewDidScroll"]) then
        local function scrollViewDidScroll(tab)
            owner:scrollViewDidScroll(tab)
        end
        tableView:setDelegate()
        tableView:registerScriptHandler(scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
    end

    if owner and "function" == type(owner["tableCellTouched"]) then
        local function tableCellTouched(tab, cell)
            return owner:tableCellTouched(tab, cell)
        end
        tableView:setDelegate()
        tableView:registerScriptHandler(tableCellTouched,cc.TABLECELL_TOUCHED)
    end

    if owner and "function" == type(owner["tableCellHighlight"]) then
        local function tableCellHighlight(tab, cell)
            return owner:tableCellHighlight(tab, cell)
        end
        tableView:setDelegate()
        tableView:registerScriptHandler(tableCellHighlight,cc.TABLECELL_HIGH_LIGHT)
    end

    if owner and "function" == type(owner["tableCellUnhighlight"]) then
        local function tableCellUnhighlight(tab, cell)
            return owner:tableCellUnhighlight(tab, cell)
        end
        tableView:setDelegate()
        tableView:registerScriptHandler(tableCellUnhighlight,cc.TABLECELL_UNHIGH_LIGHT)
    end

    local function cellSizeForTable(tab, idx)
        --MM:如果tv的元素高度并不相等，则交由程序员自行实现，直接返回。
        if owner and "function" == type(owner["cellSizeForTable"]) then
            return owner:cellSizeForTable(tab, idx)
        end
        return tvp.cellSize.width, tvp.cellSize.height
    end
    tableView:registerScriptHandler(cellSizeForTable, cc.TABLECELL_SIZE_FOR_INDEX)

    local function tableCellAtIndex(tab, idx)
        -- Dprint("tableCellAtIndex path/idx = ", tvp.cellPath, idx)
        if tvp.dataSource == nil then
            return nil
        end

        if idx >= tvp.cellNumber then
            return nil
        end

        local info = tvp.dataSource[idx + 1]
        local cell = tab:dequeueCell() --BankRecordCell

        if nil == cell then
            cell = self:createCell(tvp.cellPath, idx, info)
        end

        self:refreshCell(cell, info, idx, tab)

        return cell
    end
    tableView:registerScriptHandler(tableCellAtIndex, cc.TABLECELL_SIZE_AT_INDEX)

    local function numberOfCellsInTableView(tab)
        return tvp.cellNumber
    end
    tableView:registerScriptHandler(numberOfCellsInTableView, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)

    local function tableCellWillRecycle(tab, cell)
        --
    end
    tableView:registerScriptHandler(tableCellWillRecycle, cc.TABLECELL_WILL_RECYCLE)
end

function TableViewSmoker:refreshTableView(ui, tvName, data)
    if type(tvName) ~= "string" then
        Dprint("TableViewSmoker:refreshTableView error! tvName got wrong type!")
        return
    end

    if type(ui.tvDict) ~= "table" then
        Dprint("TableViewSmoker:refreshTableView error! tvDict is broken!")
        return
    end

    local tvp = ui.tvDict[tvName]
    if nil == tvp then
        Dprint("TableViewSmoker:refreshTableView error! tvp is nil! name=" .. tvName)
        return
    end

    -- Dprint("TableViewSmoker:refreshTableView ui/tvName/data", ui, tvName, data)
    
    tvp.dataSource = data
    tvp.cellNumber = nil == data and 0 or #data
    -- Dprint("tvName/tv/entity", tvName, tvp, tvp.entity)
    
    local originOffset
    if tvp.entity._reloadOneMoreTime then originOffset = tvp.entity:getContentOffset() end
    tvp.entity:reloadData()
    if originOffset and tvp.entity._saveOriginOffset then 
        local maxOffset = tvp.entity:maxContainerOffset()
        local minOffset = tvp.entity:minContainerOffset()
        
        if originOffset.x > maxOffset.x then originOffset.x = maxOffset.x end
        if originOffset.y > maxOffset.y then originOffset.y = maxOffset.y end
        if originOffset.x < minOffset.x then originOffset.x = minOffset.x end
        if originOffset.y < minOffset.y then originOffset.y = minOffset.y end
        
        tvp.entity:setContentOffset(originOffset) 
    end
    tvp.entity._reloadOneMoreTime = true

    --当全部可见TableView不可移动
    if tvp.entity._notMoveWhenAllShow then
        local size = tvp.entity:getContentSize()
        local viewSize = tvp.entity:getViewSize()
        if size.height < viewSize.height then
            tvp.entity:setTouchEnabled(false)
        end
    end
end

return TableViewSmoker


