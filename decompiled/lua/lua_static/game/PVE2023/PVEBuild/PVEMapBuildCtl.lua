--pveMapBuild 控制类
local PVEMapBuildCtl = class("PVEMapBuildCtl")
local PVEMapConst = Drequire("game.PVE2023.PVEMapConst")
local buildConfig = {
    ["0"] = {view="", 
            model="game.PVE2023.PVEBuild.Model.PVEBuildDefaultModel"},
    ["1"] = {view="game.PVE2023.PVEBuild.View.PVEBuildEventView", 
            model="game.PVE2023.PVEBuild.Model.PVEBuildEventModel"},
    ["2"] = {view="game.PVE2023.PVEBuild.View.PVEBuildDonateView", 
            model="game.PVE2023.PVEBuild.Model.PVEBuildDonateModel"},
    ["3"] = {view="", 
            model="game.PVE2023.PVEBuild.Model.PVEBuildFightModel"},
    ["4"] = {view="game.PVE2023.PVEBuild.View.PVEBuildTreatView", 
            model="game.PVE2023.PVEBuild.Model.PVEBuildTreatModel"},
    ["5"] = {view="game.PVE2023.PVEBuild.View.PVEBuildRecruitView", 
            model="game.PVE2023.PVEBuild.Model.PVEBuildRecruitModel"},
    ["6"] = {view="game.PVE2023.PVEBuild.View.PVEBuildExchangeView", 
            model="game.PVE2023.PVEBuild.Model.PVEBuildExchangeModel"},
    ["7"] = {view="", 
            model=""},
    ["8"] = {view="", 
            model=""},
    ["9"] = {view="game.PVE2023.PVEBuild.View.PVEBuildTaskView", 
            model="game.PVE2023.PVEBuild.Model.PVEBuildTaskModel"},
    ["10"] = {view="game.PVE2023.PVEBuild.View.PVEBuildTradeView", 
            model="game.PVE2023.PVEBuild.Model.PVEBuildTradeModel"},
    ["11"] = {view="game.PVE2023.PVEBuild.View.PVEBuildPayItemView", 
            model="game.PVE2023.PVEBuild.Model.PVEBuildPayItemModel"},
}

local _PVEMapBuildCtlInstance = nil

function PVEMapBuildCtl.getInstance()
    if not _PVEMapBuildCtlInstance then
        _PVEMapBuildCtlInstance = PVEMapBuildCtl.new()
    end
    return _PVEMapBuildCtlInstance
end

function PVEMapBuildCtl:ctor()
    
end

function PVEMapBuildCtl:getViewByModuelType(moduelType)
    if buildConfig[moduelType] then
        return buildConfig[moduelType].view
    else
        return ""
    end
end

function PVEMapBuildCtl:getModelByModuelType(moduelType)
    if buildConfig[moduelType] then
        return buildConfig[moduelType].model
    else
        return ""
    end
end

function PVEMapBuildCtl:addTimeSpr(node)
    local sfTime = utils.getSafeSpriteFrame("icon_time.png","blankFrame.png")
    local sprTime = cc.Sprite:createWithSpriteFrame(sfTime)
    node:addChild(sprTime)
end

function PVEMapBuildCtl:addItemNode(node, items, showOwnNum)
    
    local len = #items - 1
    local adaptNum = 5
    local cellShowSize = 80
    local cellOriginSize = 150
    local cellScale = 0.65
    local scrollWidth = 500
    local scrollHeight = 84

    local function addCell(parent, posX, posY)
        for k, v in ipairs(items) do
            v.showOwnNum = atoi(showOwnNum)
            v.isSelected = false
            v.showDetail = true
            v.data = v
            local cell = Drequire("game.PVE2023.PVEBuild.View.PVEBuildExchangeCell"):create()
            cell:refreshCell(v, k)
            parent:addChild(cell)
            cell:setScale(cellScale)
            cell:setPosition(ccp(posX, posY))
            posX = posX + cellShowSize
        end
        return posX
    end

    if len < adaptNum then
        node:removeAllChildren()
        local posX = -len/2 * cellShowSize - cellOriginSize * cellScale / 2
        addCell(node, posX, -cellShowSize/2)
    else
        for k, v in ipairs(items) do
            v.showOwnNum = atoi(showOwnNum)
            v.isSelected = false
            v.showDetail = true
            v.data = v
        end

        local cellSizeForTable = function(tab, idx)
            return cellShowSize, cellShowSize
        end
    
        local tableCellAtIndex = function(tab, idx)
            local cell = tab:dequeueCell()
            if not cell then
                cell = Drequire('game.PVE2023.PVEBuild.View.PVEBuildExchangeCell'):create()
            end
            cell:setScale(cellScale)
            cell:refreshCell(items[idx+1], idx)
            return cell
        end
    
        local numberOfCellsInTableView = function(tab, idx)
            return #items
        end

        local off = nil

        if node:getChildByTag(666) then
            local child = node:getChildByTag(666)
            off = child:getContentOffset()
            -- child:reloadData()
            -- child:setContentOffset(off)
            -- return
        end
        node:removeAllChildren()
        local viewSize = cc.size(scrollWidth, scrollHeight)    
        local tableView = cc.TableView:create(viewSize)
        tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        tableView:setDelegate()
        tableView:registerScriptHandler(function(tab, idx) return cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        tableView:registerScriptHandler(function(tab, idx) return tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        tableView:registerScriptHandler(function(tab) return numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        tableView:setPosition(CCPoint(-scrollWidth/2, -scrollHeight/2))
        node:addChild(tableView)
        tableView:setTag(666)
        tableView:reloadData()
        if off ~= nil then
            tableView:setContentOffset(off)
        end
    end
end

function PVEMapBuildCtl:getPuid()
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local puid = playerInfo:getProperty("puid")
    return puid
end

function PVEMapBuildCtl:reqExchange(cityIndex, exchangeConfigId)
    local rp= {
        {"point", CCInteger:create(cityIndex)},
        {"type", CCInteger:create(PVEMapConst.MarchType.PVE_WORLD_MOVE)},
        {"moduleType",CCInteger:create(PVEMapConst.BUILD_MOEULE_TYPE.MODULE_TYPE_6_EXCHANGE)},
        {"exchangeConfigId",CCString:create(exchangeConfigId)},
    }
    utils.requestServer( 'pve.world.march', rp, nil, function ( tbl, params )
        local instance =  PVEMapController:call("getInstance")
        if tbl["$_monitor_log_$"] and tbl["$_monitor_log_$"].ownerUid == self:getPuid() then
            local info = tolua.cast(params:objectForKey("$_monitor_log_$"), "CCDictionary")
            if info then
                instance:call("handleMyMarchBegin", info)
            end
        end
        
    end ,nil, function(tbl)
        if tbl and tbl.errorCode then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang(tbl.errorCode))
        end
    end)
end

function PVEMapBuildCtl:reqStopExchange(cityIndex)
    utils.requestServer( 'pveExchange.finish', nil, nil, function ( tbl, params )
        gNotifierCenter:trigger("MsgPVEMapBuildStopExchange", cityIndex)
        if tbl.succ == "1" then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang("620117"))
        else
            CCCommonUtilsForLua:call("flyHint", "", "", _lang("45000344"))
        end
        -- 刷装备数据
        PveEquipmentMgr.getInstance():getEquipCommod():reqData()
    end ,nil, function(tbl)
        if tbl and tbl.errorCode then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang(tbl.errorCode))
        end
    end)
end

function PVEMapBuildCtl:reqTask(cityIndex, taskId)
    local rp= {
        {"point", CCInteger:create(cityIndex)},
        {"type", CCInteger:create(PVEMapConst.MarchType.PVE_WORLD_MOVE)},
        {"moduleType",CCInteger:create(PVEMapConst.BUILD_MOEULE_TYPE.MODULE_TYPE_9_TASK)},
        {"taskId",CCString:create(taskId)},
    }
    utils.requestServer( 'pve.world.march', rp, nil, function ( tbl, params )
        local instance =  PVEMapController:call("getInstance")
        if tbl["$_monitor_log_$"] and tbl["$_monitor_log_$"].ownerUid == self:getPuid() then
            local info = tolua.cast(params:objectForKey("$_monitor_log_$"), "CCDictionary")
            if info then
                instance:call("handleMyMarchBegin", info)
            end
        end
    end ,nil, function(tbl)
        if tbl and tbl.errorCode then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang(tbl.errorCode))
        end
    end)
end

function PVEMapBuildCtl:reqPay(cityIndex, anyPay)
    local rp= {
        {"point", CCInteger:create(cityIndex)},
        {"type", CCInteger:create(PVEMapConst.MarchType.PVE_WORLD_MOVE)},
        {"moduleType",CCInteger:create(PVEMapConst.BUILD_MOEULE_TYPE.MODULE_TYPE_10_ANYPAY)},
        {"anyPay", anyPay},
    }
    utils.requestServer( 'pve.world.march', rp, nil, function ( tbl, params )
        local instance =  PVEMapController:call("getInstance")
        if tbl["$_monitor_log_$"] and tbl["$_monitor_log_$"].ownerUid == self:getPuid() then
            local info = tolua.cast(params:objectForKey("$_monitor_log_$"), "CCDictionary")
            if info then
                instance:call("handleMyMarchBegin", info)
            end
        end
    end ,nil, function(tbl)
        if tbl and tbl.errorCode then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang(tbl.errorCode))
        end
    end)
end

function PVEMapBuildCtl:reqPayItem(cityIndex)
    local rp= {
        {"point", CCInteger:create(cityIndex)},
        {"type", CCInteger:create(PVEMapConst.MarchType.PVE_WORLD_MOVE)},
        {"moduleType",CCInteger:create(PVEMapConst.BUILD_MOEULE_TYPE.MODULE_TYPE_11_PAYITEM)},
    }
    utils.requestServer( 'pve.world.march', rp, nil, function ( tbl, params )
        local instance =  PVEMapController:call("getInstance")
        if tbl["$_monitor_log_$"] and tbl["$_monitor_log_$"].ownerUid == self:getPuid() then
            local info = tolua.cast(params:objectForKey("$_monitor_log_$"), "CCDictionary")
            if info then
                instance:call("handleMyMarchBegin", info)
            end
        end
    end ,nil, function(tbl)
        if tbl and tbl.errorCode then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang(tbl.errorCode))
        end
    end)
end

function PVEMapBuildCtl:showTipsPVEWorldMoveAfter(data)
    local tips = {
        ["2"] = {"52630527", "52631448"},
        ["4"] = {"52631449", "52631450"},
        ["5"] = {"52631451", "52631452"},
        ["9"] = {"52631092", "52631454"},
        ["10"] = {"52631455", "52631456"},
        ["11"] = {"52631478", "52631479"},
    }
    if data.flag == "1" then
        if data.moduleType and tips[data.moduleType] then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang(tips[data.moduleType][1]))
        else
            CCCommonUtilsForLua:call("flyHint", "", "", _lang("45000344"))
        end 
    else
        if data.moduleType and tips[data.moduleType] then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang(tips[data.moduleType][2]))
        else
            CCCommonUtilsForLua:call("flyHint", "", "", _lang("52631457"))
        end
    end
    -- 刷装备数据
    PveEquipmentMgr.getInstance():getEquipCommod():reqData()
end

return PVEMapBuildCtl
