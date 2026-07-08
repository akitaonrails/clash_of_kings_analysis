--AlchemyWorkShopCtl 控制类
local AlchemyWorkShopCtl = class("AlchemyWorkShopCtl")
local _AlchemyWorkShopCtlInstance = nil

function AlchemyWorkShopCtl.getInstance()
    if not _AlchemyWorkShopCtlInstance then
        _AlchemyWorkShopCtlInstance = AlchemyWorkShopCtl.new()
    end
    return _AlchemyWorkShopCtlInstance
end

function AlchemyWorkShopCtl:ctor()
    self.model = require("game.workShop.Alchemy2024.AlchemyWorkShopModel"):create()
end

function AlchemyWorkShopCtl:setFormulaRewardNode(iconNode, formulaId, numLabel, nameLabel, numCount)
    local formulaConfig = self.model:getFormulaConfigById(formulaId)
    if not table.isNilOrEmpty(formulaConfig) then
        local itemIds = formulaConfig.itemIds
        local info = string.split(itemIds, ";")
        local itemInfo = {
            type = "7",
            value = {
                id = info[1],
                num = tonumber(info[2]) * numCount,
            },
            -- txtBg = atoi(info.num) > 0
        }
        nameLabel:setString(getLang(CCCommonUtilsForLua:getPropByIdGroup("goods",info[1], "name")))
        LibaoCommonFunc.createRewardItemInfo(itemInfo, iconNode, 90, nil, numLabel, nil, true)
    end
end

function AlchemyWorkShopCtl:setFormulaNode(iconNode, formulaId, numLabel, num, qualitySpr)
    local formulaConfig = self.model:getFormulaConfigById(formulaId)
    if not table.isNilOrEmpty(formulaConfig) then
        local sfIcon = utils.getSafeSpriteFrame(formulaConfig.icon .. ".png","blankFrame.png")
        local sprIcon = cc.Sprite:createWithSpriteFrame(sfIcon)
        sprIcon:setScale(90/sprIcon:getContentSize().width)
        iconNode:addChild(sprIcon)

        if numLabel then
            numLabel:setString(num)
        end

        if qualitySpr then
            local colorstr = CCCommonUtilsForLua:call("getToolBgByColor", atoi(formulaConfig.quality))
            local sfQuality = utils.getSafeSpriteFrame(colorstr,"blankFrame.png")
            qualitySpr:setSpriteFrame(sfQuality)
        end
    end
end

function AlchemyWorkShopCtl:getAlchemyItems(configStr, itemType, configMaxNum)
    local fullState = true
    local items = {}
    if string.isNilOrEmpty(configStr) then
        return items
    end
    local maxNum = atoi(configMaxNum)
    local arr = string.splitNSep(configStr, "|;")
    for i,v in ipairs(arr) do
        -- itemType: 0-道具  1-配方
        local itemId = atoi(v[1])
        local itemNum = atoi(v[2])
        local tmp = {itemId=v[1], itemType=itemType, num=itemNum}
        local itemInfo = ToolController:call("getToolInfoByIdForLua", tonumber(itemId))
        local own_num = itemInfo and itemInfo:call("getCNT") or 0
        if not string.isNilOrEmpty(configMaxNum) then
            local makeNum = 0
            if not string.isNilOrEmpty(v[2]) and own_num > 0 then
                makeNum = math.floor(own_num / itemNum)
            end
            if makeNum < maxNum then
                maxNum = makeNum
            end
            tmp.makeNum = makeNum
        end
        table.insert(items, tmp)
        if own_num < itemNum then
            fullState = false
        end
	end
    return items,fullState,maxNum
end

function AlchemyWorkShopCtl:addAlchemyItemNode(node, configStr, showOwnNum, itemType, makeNum, showNameLb)
    local items = self:getAlchemyItems(configStr, itemType)
    
    local cellShowSize = showNameLb and 125 or 110 
    local cellScale = 0.8
    local width = #items * cellShowSize
    local scrollWidthMax = 500
    local scrollWidth = width>scrollWidthMax and scrollWidthMax or width
    local scrollHeight = showNameLb and 140 or 115

    for k, v in ipairs(items) do
        v.showOwnNum = atoi(showOwnNum)
        v.isSelected = false
        v.showDetail = true
        v.showNameLb = showNameLb
        if atoi(makeNum) > 0 then
            v.num = v.num * atoi(makeNum)
        end
    end

    local cellSizeForTable = function(tab, idx)
        return cellShowSize, cellShowSize
    end

    local tableCellAtIndex = function(tab, idx)
        local cell = tab:dequeueCell()
        if not cell then
            cell = Drequire('game.workShop.Alchemy2024.AlchemyWorkShopIllustratedCell'):create()
        end
        cell:setScale(cellScale)
        cell:refreshCell(items[idx+1], idx)
        return cell
    end

    local numberOfCellsInTableView = function(tab, idx)
        return #items
    end

    local off = nil
    local tableView = node:getChildByTag(666)
    if not tableView then
        local viewSize = cc.size(scrollWidth, scrollHeight)    
        tableView = cc.TableView:create(viewSize)
        tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
        tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        tableView:setDelegate()
        tableView:registerScriptHandler(function(tab, idx) return cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        tableView:registerScriptHandler(function(tab, idx) return tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        tableView:registerScriptHandler(function(tab) return numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        tableView:setPosition(CCPoint(-scrollWidth/2, -scrollHeight/2))
        node:addChild(tableView)
        tableView:setTag(666)
    else
        off = tableView:getContentOffset()
    end
    
    tableView:reloadData()
    if off ~= nil then
        tableView:setContentOffset(off)
    end
    tableView:setTouchEnabled(scrollWidth >= scrollWidthMax)
end

function AlchemyWorkShopCtl:setLogDesc(infoList, content, fontSize, fontColor)
	infoList:removeAllChildren()
    if not fontSize then fontSize = 18 end
    if not fontColor then fontColor = cc.c3b(188,188,188) end
    local ContentLabel = cc.Label:createWithSystemFont(content, "Helvetica", fontSize, cc.size(0.0,0))
    ContentLabel:setPosition(cc.p(0,0))
    ContentLabel:setAnchorPoint(cc.p(0, 0))
    ContentLabel:setColor(fontColor)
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

AlchemyWorkShopCtl.CELL_STATUS = {
    LOCK = 1,      -- 未解锁
    CAN_UNLOCK = 2, -- 可解锁
    UNLOCK = 3,   -- 已解锁未制作
    CAN_MAKE = 4, -- 已解锁可制作
    MAKING = 5, -- 制作中
    FINISH = 6, -- 制作完成
}
function AlchemyWorkShopCtl:getCellStatus(data)
    local cellStatus = AlchemyWorkShopCtl.CELL_STATUS.LOCK
    if table.isNilOrEmpty(data.queue) then
        if atoi(data.formulaNum) >= atoi(data.unlockNum) 
        and atoi(data.proficiency) >= atoi(data.unlockProficiency) then
            cellStatus = AlchemyWorkShopCtl.CELL_STATUS.CAN_UNLOCK
        else
            cellStatus = AlchemyWorkShopCtl.CELL_STATUS.LOCK
        end
    else
        local queue = data.queue
        local now = WorldController:call("getInstance"):call("getTime")
        if atoi(queue.updateTime) == 0 then -- 未制作
            if table.isNilOrEmpty(queue.itemObj) then
                cellStatus = AlchemyWorkShopCtl.CELL_STATUS.UNLOCK
            else
                cellStatus = AlchemyWorkShopCtl.CELL_STATUS.CAN_MAKE
            end
            
        elseif atoi(queue.updateTime) <= now then -- 制作完成
            cellStatus = AlchemyWorkShopCtl.CELL_STATUS.FINISH
        else
            cellStatus = AlchemyWorkShopCtl.CELL_STATUS.MAKING
        end
    end
    return cellStatus
end

function AlchemyWorkShopCtl:getQueueFinishCount()
    local count = 0
    local queue = self.model.queue or {}
    for key, value in pairs(queue) do
        local cellStatus = self:getCellStatus(value)
        if cellStatus == AlchemyWorkShopCtl.CELL_STATUS.FINISH then
            count = count + 1
        end
    end
    return count
end

function AlchemyWorkShopCtl:reqGetData()
    local cmdname = 'aw_formula.getData'
    utils.requestServer( cmdname, nil, nil, function ( tbl, params )
        -- dump(tbl, "aw_formula.getData", 10)
        self.model:setFormulaData(tbl)
        gNotifierCenter:trigger("AlchemyWorkShopProduceView:refreshView")
        require("game.workShop.Alchemy2024.AlchemyWorkShopRedDotMgr").getInstance():syncData(cmdname, tbl)
    end ,nil, function(tbl)
        if tbl and tbl.errorCode then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang(tbl.errorCode))
        end
    end)
end

function AlchemyWorkShopCtl:reqActivation(formulaId)
    local rp= {
        {"formulaId",CCString:create(formulaId)},
    }
    utils.requestServer( 'aw_formula.activation', rp, nil, function ( tbl, params )
        -- dump(tbl, "aw_formula.activation", 10)
        self:reqGetData()
    end ,nil, function(tbl)
        if tbl and tbl.errorCode then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang(tbl.errorCode))
        end
    end)
end

function AlchemyWorkShopCtl:reqDecompose(formulaId)
    local rp= nil
    if not string.isNilOrEmpty(formulaId) then
        rp= {
            {"formulaId",CCString:create(formulaId)},
        }
    end
    utils.requestServer( 'aw_formula.decompose', rp, nil, function ( tbl, params )
        -- dump(tbl, "aw_formula.decompose", 10)
        self:reqGetData()
    end ,nil, function(tbl)
        if tbl and tbl.errorCode then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang(tbl.errorCode))
        end
    end)
end

function AlchemyWorkShopCtl:reqQueueExpansion(qid)
    local rp= {
        {"qid", CCInteger:create(qid)},
    }
    utils.requestServer( 'aw_formula.queueExpansion', rp, nil, function ( tbl, params )
        -- dump(tbl, "aw_formula.queueExpansion", 10)
        self:reqGetData()
    end ,nil, function(tbl)
        if tbl and tbl.errorCode then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang(tbl.errorCode))
        end
    end)
end

function AlchemyWorkShopCtl:reqMakeFormula(formulaId, qid, num)
    local rp= {
        {"formulaId", CCString:create(formulaId)},
        {"qid", CCInteger:create(qid)},
        {"num", CCInteger:create(num)},
    }
    utils.requestServer( 'aw_formula.makeFormula', rp, nil, function ( tbl, params )
        -- dump(tbl, "aw_formula.makeFormula", 10)
        self:reqGetData()
        gNotifierCenter:trigger("AlchemyWorkShopProduceView:makeFomula", tbl)
    end ,nil, function(tbl)
        if tbl and tbl.errorCode then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang(tbl.errorCode))
        end
    end)
end

function AlchemyWorkShopCtl:reqFinish(uuid)
    local rp= {
        {"uuid", CCString:create(uuid)},
    }
    utils.requestServer( 'queue.finish', rp, nil, function ( tbl, params )
        -- dump(tbl, "queue.finish", 10)
        if not table.isNilOrEmpty(tbl.itemObj and tbl.itemObj.rewardArr or {}) then
            local reward = {}
            for k, v in ipairs (tbl.itemObj.rewardArr) do--{id=v.itemId, num=v.count}
                local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(v.itemId))
                local value = {
                    count = tinfo and tostring(tinfo:call("getCNT")) or tostring(v.num),
                    itemId = v.itemId,
                    rewardAdd = v.num,
                    uuid = tinfo and tinfo:call("getUuid") or ""
                }
                table.insert(reward, {["type"]="7", ["value"] = value})
            end
            createTableFlyReward(reward, false)
        end
        self:reqGetData()
    end ,nil, function(tbl)
        if tbl and tbl.errorCode then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang(tbl.errorCode))
        end
    end)
end

function AlchemyWorkShopCtl:reqReceive(formulaId, qid, num)
    utils.requestServer( 'aw_formula.receive', nil, nil, function ( tbl, params )
        -- dump(tbl, "aw_formula.receive", 10)
        if not table.isNilOrEmpty(tbl.rewardArr ) then
            
            local reward = {}
            for k, v in ipairs (tbl.rewardArr) do
                table.insert(reward, {["type"]="7", ["value"] = v})
            end
            createTableFlyReward(reward)
        end
        self:reqGetData()
    end ,nil, function(tbl)
        if tbl and tbl.errorCode then
            CCCommonUtilsForLua:call("flyHint", "", "", _lang(tbl.errorCode))
        end
    end)
end

return AlchemyWorkShopCtl
