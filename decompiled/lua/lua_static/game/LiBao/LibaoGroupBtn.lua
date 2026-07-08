-- @Author: tangwen
-- @Date:   2019-06-18 13:32:46
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-01-15 14:37:28

local LibaoGroupBtn = class("LibaoGroupBtn",cc.Node)

local itemTabCell = class("itemTabCell", function()
    return CCTableViewCell:new()
end)


local itemTabCellSize = cc.size(143, 44)
function itemTabCell:create(param)
    itemTabCellSize = param.cellSize or itemTabCellSize
    self:setContentSize(itemTabCellSize)
    local bg = CCLoadSprite:call("createSprite","Alliance_Ranking.png")
    self:addChild(bg)
    bg:setPosition(cc.p(itemTabCellSize.width*0.5, itemTabCellSize.height * 0.5))
    local bgSize = bg:getContentSize()
    bg:setScaleX((itemTabCellSize.width - 20)/ bgSize.width)
    bg:setScaleY((itemTabCellSize.height - 8) / bgSize.height)
    bg:setVisible(false)
    self.m_bg = bg

    local name = cc.Label:createWithSystemFont("", "Helvetica", 24, cc.size(0.0,0))
    name:setColor(cc.c3b(255, 242, 179))
    self.m_name = name
    self:addChild(name)
    name:setPosition(cc.p(itemTabCellSize.width*0.5, itemTabCellSize.height*0.5))

    local line = CCLoadSprite:call("createSprite","Items_tips33.png")
    self:addChild(line)
    line:setPosition(cc.p(itemTabCellSize.width*0.5, itemTabCellSize.height - 2))
    line:setScaleX(0.6)
    self.m_line = line
    self:refresh(param)
    return self
end

function itemTabCell:refresh(param)
    self.m_key = param.itemName
    self.m_curIndex = param.curIndex
    self.m_index = param.index
    self.m_name:setString(param.itemName or "") --getLang(param.itemName or "default")

    self.m_bg:setVisible(param.index == param.curIndex)

    self.m_line:setVisible(param.index ~= 1)
end

function LibaoGroupBtn.create( nameList,call_back,ui_cfg,curShowIndex )
    local ret = LibaoGroupBtn.new()
    ret:initWithParam(nameList,call_back,ui_cfg,curShowIndex)
    return ret
end

function LibaoGroupBtn:getCurShowIndex(  )
    return self.m_showIndex
end

function LibaoGroupBtn:initWithParam( nameList,call_back,ui_cfg,curShowIndex )
    assert(nameList)

    self.m_tableViewTag = 201
    self.nameList = nameList
    self.m_showIndex = curShowIndex or 1
    self.m_call_back = call_back or function (  )
        
    end

    ui_cfg = ui_cfg or {
        t_heigth = 460,
        itemTabCellSize = cc.size(143, 44),
    }

    self.m_ui_cfg = ui_cfg

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = ui_cfg.ccbiURL or "ccbi/Lua_LibaoGroupBtn.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        print("LibaoGroupBtn loadccb Lua_LibaoGroupBtn error")
        return false
    end

    self:addChild(nodeccb)

    -- self:makeTouchBtn()
    self:setTabVisible(false)
end

function LibaoGroupBtn:setCompPosition( pos )
    self:setPosition(pos)
    if self.m_touchBtn then
        self.m_touchBtn:setPosition(cc.p(-pos.x,-pos.y))
    end
end

function LibaoGroupBtn:makeTouchBtn(  )
    local btn = cc.ControlButton:create("", "Helvetica", 22)
    CCCommonUtilsForLua:call("setButtonSprite", btn, "blankFrame.png")
    btn:setSwallowsTouches(false)
    self.m_touchBtn = btn
    self:addChild(btn,-1)

    local iconSize = cc.Director:getInstance():getIFWinSize()
    btn:setPreferredSize(iconSize)
    btn:setAnchorPoint(cc.p(0,0))
    btn:addHandleOfControlEvent(handler(self,self.onClickBtn), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
end

--[[
    点开或关闭按钮组
]]
function LibaoGroupBtn:onClickBtn( pSender,pEvent )
    require("game.LiBao.ModifyLibaoMgrV1").getInstance():emitPriceGroupEvent()
    if not self.m_TabListNode:isVisible() then
        -- self.m_TabListNode:setVisible(true)
        self:setTabVisible(true)
        if self.m_tableView then
            self.m_tableView:setTableTouchEnabled(false)
        end
        self:initTabListData()
    else
        -- self.m_TabListNode:setVisible(false)
        self:setTabVisible(false)
        if self.m_tableView then
            self.m_tableView:setTableTouchEnabled(true)
        end
    end
end

function LibaoGroupBtn:setTabVisible( isVisi )
    self.m_curVisible = isVisi
    self.m_TabListNode:setVisible(isVisi)
    self.m_swaTouchBtn:setVisible(isVisi)
    if self.m_touchBtn then
        self.m_touchBtn:setVisible(isVisi)
    end
    local param = {["isVisi"]=isVisi}
    local array = luaTableToDict(param)
    CCSafeNotificationCenter:postNotification("LibaoGroupBtn.setTabVisible", array)
end

function LibaoGroupBtn:reset( nameList,cb )
    self.nameList = nameList
    if cb then
        self.m_call_back = cb
    end
    self.m_tabListTableView = nil
    self:initTabListData()

end

function LibaoGroupBtn:setCurShow( idx )
    self.m_showIndex = idx
    if self.m_tabListTableView then
        self.m_tabListTableView:reloadData()
    end
end

function LibaoGroupBtn:initTabListData()
    local ui_cfg = self.m_ui_cfg
    local itemTabCellSize = ui_cfg.itemTabCellSize
    -- cc.size(143, 44)
    if not self.m_tabListTableView then
        local height = math.min( itemTabCellSize.height * #self.nameList,ui_cfg.t_heigth)
        local listViewSize = cc.size(itemTabCellSize.width, height)
        self.m_TabListNode:setContentSize(listViewSize)
        self.m_TabListBg:setPreferredSize(cc.size(itemTabCellSize.width, height+10))
        self.m_TabListBg:setPositionY(height + 5)

        local function createFunc(index)
            return itemTabCell.new():create({
                itemName = self.nameList[index + 1],
                index = index + 1,
                curIndex = self.m_showIndex
                })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemName = self.nameList[index+1],
                index = index + 1,
                curIndex = self.m_showIndex
                })
        end

        local function touchFunc(cell)
            if not self.m_curVisible then
                return
            end
            if cell.m_index ~= self.m_showIndex then
                self.m_showIndex = cell.m_index
                self.m_tabListTableView:reloadData()
                self:setTabVisible(false)

                -- 切换显示
                self.m_call_back(cell.m_index)
            else
                self:setTabVisible(false)
            end
        end

        local function cellSizeFunc(view, index)
            return itemTabCellSize
        end

        self.m_tabListTableView = require("game.utility.TableViewExt").new({
            size        = listViewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            cellNum     = #self.nameList,
            cellSize    = itemTabCellSize,
            cellSizeFunc = cellSizeFunc,
            touchFunc = touchFunc,
        })

        if self.m_TabListNode:getChildByTag(self.m_tableViewTag) then
            self.m_TabListNode:removeChildByTag(self.m_tableViewTag)
        end

        self.m_tabListTableView:setSwallowsTouches(true)
        self.m_tabListTableView:setTag(self.m_tableViewTag)
        self.m_TabListNode:addChild(self.m_tabListTableView)
    else
        self.m_tabListTableView:resetListByNumChange(#self.nameList)
    end
end

function LibaoGroupBtn:accessOriPos( var )
    if var then
        self.m_oriPos = var
    end
    return self.m_oriPos
end

function LibaoGroupBtn:onControlButton2()
    
end
return LibaoGroupBtn