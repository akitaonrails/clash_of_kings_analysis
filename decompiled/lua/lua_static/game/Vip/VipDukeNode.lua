

local VipDukeHead = Drequire("game.Vip.VipDukeHead")
local VipDukePageCell = Drequire("game.Vip.VipDukePageCell")
local VipDukeNode = class("VipDukeNode",cc.Node)


function VipDukeNode:ctor(tableViewSize,data)
    data = data or self:getMgrIns():getNobilityData()
    self:initView(tableViewSize,data)
end

function VipDukeNode:onCleanup(  )
    self:getMgrIns():getNobilityEvent():remove(self.onNobilityResp,self)
    self:getMgrIns():getDukePointEvent():remove(self.onNobilityResp,self)

    if self.m_shopNodeImpl then
        self.m_shopNodeImpl:onCleanup()
    end
end

function VipDukeNode:refreshData( data )
    if table.isNilOrEmpty( data ) then
        self.m_allData = {pageData={},rewardData={}}
        return
    end

    self.m_data = data
    local r = {}
    local mgrIns = self:getMgrIns()
    local diamond_libaos = mgrIns:getDukeDiamonLibao()
    for i,v in ipairs(data.nobilityArray) do
        local lvl = v.level
        if lvl ~= '0' then
            local libao_info = mgrIns:getDukeDiamonLibaoByLvl(lvl,diamond_libaos)
            if not libao_info then
                -- libao_info = mgrIns:getDukeDiamonLibaoByLvl("2",diamond_libaos)
                -- utils.flyHint('no libao of nobilityLevel' .. lvl)
            end
            local t = {pageData=v,rewardData={mgrIns:getLocalDataWhole(lvl)},libao_info=libao_info,page_all_data=data}
            table.insert(r,t)
        end
    end
    self.m_allData = r
end

function VipDukeNode:initView(tableViewSize,data)
    CCLoadSprite:call("loadDynamicResourceByName", "VipDukeSysFun_face")
    CCLoadSprite:call('doResourceByCommonIndex', 5, true)

    utils.loadCCB( self, 'ccbi/VipDukeNode.ccbi' )

    self.m_switch_uis = {
        {self.m_listNode,self.m_introBg},
        {}
    }

    self.m_tableViewSize = tableViewSize
    self.m_listNode:setContentSize( tableViewSize )

    self:refreshData(data)
    self.m_headNode = VipDukeHead:create(self, data)
    self:createTableView()
    self.m_headNode:refresh(data)
    self:setPageToHeadData(data)

    function onTouch(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchLayer:setTouchEnabled(true)
    self.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.m_touchLayer:setSwallowsTouches(false)

    self:toggleShop(false)

    utils.getExtendClass( 'pageViewArrow' ):create(self.m_tableViewList,{self.m_arrowLeft,self.m_arrowRight})

    self:getMgrIns():getNobilityEvent():add(self.onNobilityResp,self)
    self:getMgrIns():getDukePointEvent():add(self.onNobilityResp,self)
    -- 
    self:registerScriptHandler(function(event) 
        if event == "cleanup" then
            self:onCleanup()
        end
    end)
end

function VipDukeNode:setPageToHeadData(head_data)
    if table.isNilOrEmpty(self.m_allData) or table.isNilOrEmpty(head_data) then
        return
    end
    if not self.m_tableViewList then
        return
    end
    for idx, x in ipairs(self.m_allData) do
        if x.pageData.level == head_data.nowLevel then
            self.m_tableViewList:moveNextCell(idx-1,true)
            break
        end
    end
end

function VipDukeNode:showArrow(isShow)
    if self.m_arrowShow == isShow then
        return
    end
    self.m_arrowShow = isShow
    local arrow = {self.m_arrowLeft,self.m_arrowRight}

    if isShow then
        for _,v in ipairs(arrow) do
            v:setVisible(not not v.m_temp_show_)
        end
    else
        for _,v in ipairs(arrow) do
            v.m_temp_show_ = v:isVisible()
            v:setVisible(false)
        end
    end
end

function VipDukeNode:onTouchBegan(x, y)
    if not self:isVisible(  ) then
        return false
    end

    if not self.m_listNode:isVisible(  ) then
        return false
    end

    if not self.m_shopNode:isVisible(  ) then
        return false
    end

    self.touchType = 0
    self.touch_x = x
    self.touch_y = y
    self.isMoving = -1   -- -1未开始，0开始滑动，1横向，2纵向

    if touchInside(self.m_listNode, x, y) then
        self.touchType = 100
        self.isMoving = 0
        return true
    end

    return false
end

function VipDukeNode:onTouchMoved(x, y)
    if self.touchType == 100 then
        if self.isMoving == 0 and ccpSquareDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 200 then
            -- 有滑动了，
            local offX = math.abs(self.touch_x - x)
            local offY = math.abs(self.touch_y - y)
            if offX > offY then
                self.isMoving = 1
                -- 开始左右滑动，通知tableView,并禁用table上的scrollview
                -- self.m_tableViewList:onTouchBegan(self.touch_x, self.touch_y)
                -- self.m_tableViewList:onTouchMoved(x, y)
                self.m_curCell:setScrollViewEnabled(false)
            else
                self.isMoving = 2
                self.m_tableViewList:setTableTouchEnabled(false)
            end
        elseif self.isMoving == 1 then
            -- 左右滑动
            -- self.m_tableViewList:onTouchMoved(x, y)
        elseif self.isMoving == 2 then
        end
    end
end

function VipDukeNode:onTouchEnded(x, y)
    if self.touchType == 100 then
        if self.isMoving == 1 then
            self.m_curCell:setScrollViewEnabled(true)
            -- self.m_tableViewList:onTouchEnded(x, y)
        else
            self.m_tableViewList:setTableTouchEnabled(true)
        end
    end
end

function VipDukeNode:createTableView()
    local listViewSize = self.m_listNode:getContentSize()
    -- utils.showALayout( self.m_listNode, listViewSize )

    local function createFunc(index)
        if index >= 0 and index < #self.m_allData then
            return VipDukePageCell.new():create(self.m_allData[index+1],index+1,listViewSize)
        end
    end

    local function refreshFunc(cell, index)
        cell:refresh(self.m_allData[index+1],index + 1)
    end

    local function cellMoveEvent(cell, index)
        self.m_curVipIndex = index + 1
        self.m_curCell = cell
        self:setCellTitle(self.m_allData[index+1])
        -- self:refreshView()
    end

    --TableViewPage
    self.m_tableViewList = require("game.utility.TableViewPage").new({
        size = listViewSize,
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellNum     = #self.m_allData,
        cellSize    = listViewSize,
    })

    self.m_listNode:addChild(self.m_tableViewList)
end

function VipDukeNode:setCellTitle( param )
    if table.isNilOrEmpty( param ) then
        return
    end
    -- set head title
    local findInfo = table.find( param.rewardData, function ( cur )
        return not not cur.package
    end )

    local headTitle = findInfo and getLang( '350476',getLang( findInfo.nobility ) )
    if headTitle then
        self.m_introDesc:setString( headTitle )
    end
end

function VipDukeNode:_findLevelInfo( lvl,data )
    data = data or self.m_data
    if not table.isNilOrEmpty( data ) then
        return table.find( self.m_data, function ( cur )
            return cur.level == lvl
        end )
    end
end

function VipDukeNode:getMgrIns(  )
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.Vip.VipDukeMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function VipDukeNode:toggleShop( isShop )
    if self.m_curToggleState == isShop then
        return
    end

    self.m_curToggleState = isShop

    local idx = isShop and 2 or 1

    self.m_tableViewList:setTableTouchEnabled( not isShop )

    self.m_leftBtnTxt:setString( getLang(isShop and "108572" or "350169") )
    self:showArrow( not isShop )
    -- CCCommonUtilsForLua:setButtonTitle(getLang(isShop and "350169" or "108572"), self.m_leftBtn)

    if idx == 2 and table.isNilOrEmpty( self.m_switch_uis[2] ) then
        local list_size = self.m_listNode:getContentSize(  )

        self.m_shopNode:setContentSize( list_size )
        local tn = Drequire("game.Vip.VipDukeShop"):create(list_size)
        self.m_shopNode:addChild(tn)
        self.m_shopNodeImpl = tn
        table.insert(self.m_switch_uis[2],self.m_shopNode)
    end

    for i,v in ipairs(self.m_switch_uis) do
        local vFlag = i == idx
        for _,v1 in ipairs(v) do
            v1:setVisible( vFlag )
        end
    end
end

function VipDukeNode:onShopClick( pSender )
    local preve_state = self.m_curToggleState
    local now_state = not preve_state
    self:toggleShop(now_state)


end

function VipDukeNode:onBuyClick( pSender )
    LiBaoController.getInstance():showLiBaoView("showExchangePopup")
end

function VipDukeNode:onNobilityResp( tbl )
    self:refreshData(tbl)
    self.m_headNode:refresh(tbl)
    self.m_tableViewList:reloadData()
end

return VipDukeNode
