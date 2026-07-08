-- @Author:fenghaibin 
-- @Date: 2020-11-20
-- @Description: 圣诞赠礼 礼包页
local superClass = Drequire("game.LiBao.LibaoTabGroupView")
local ChristmasGiftLibao = class("ChristmasGiftLibao", superClass)
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
function ChristmasGiftLibao:create( firstPageId )  
    local view = ChristmasGiftLibao.new()
    if view:initView() == false then
        return nil
    end
    view:postInitView()
    return view
end

function ChristmasGiftLibao:postInitView(  )
    self:hideOldUI()
    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.m_ccbNode:setScale(1)
        self.m_ccbNode:setPosition(cc.p(0,0))
    end
end

function ChristmasGiftLibao:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.ChristmasGift.ChristmasGiftMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ChristmasGiftLibao:hideOldUI(  )
    local t = {
        self.m_TabListNode,
        self.m_switchRoot,
        self.m_split1,
    }

    for _,v in ipairs(t) do
        v:setVisible(false)
    end
end

function ChristmasGiftLibao:initExchangeInfo()
    local show_type = self:getMgrIns():getLibaoShowType()
    local r = LiBaoController.getInstance():getExchangeListByShowType(show_type)
    local r2 = {}
    if not table.isNilOrEmpty(r) then
        r2 = ModifyLibaoMgrInst:_mergeGroupData(r)
    end
    table.sort(r2, function(a ,b)
        if a.christmas_start == b.christmas_start then
            return atoi(a.id) < atoi(b.id)
        else
            return atoi(a.christmas_start) < atoi(b.christmas_start)
        end
    end)

    self.tabItemList = {clone(r2)}
    self.groupList = {}
    self.beSortList = {}

    if table.isNilOrEmpty(r2) then
        local t_size = self.m_infoList:getContentSize()
        local n_label = cc.Label:createWithSystemFont(getLang('9440329'), "Helvetica", 26)
        n_label:setAnchorPoint(ccp(0.5, 0.5))
        n_label:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
        n_label:setPosition(320, t_size.height/2)
        self.m_infoList:addChild(n_label)
    end
    self.beSortList[1] = true
end

function ChristmasGiftLibao:reinitView( )
    if self.m_saveCurCellIndex == nil then
        return
    end
    self:initExchangeInfo()
    local tbl = self.tabItemList[self.m_tableViewShowindex] or {}
    local listSize = #tbl
    self:showPageNode(#tbl)
    if self.m_tableView then
        table.sort(tbl, function(a, b) 
            if a.christmas_start == b.christmas_start then
                return atoi(a.id) < atoi(b.id)
            else
                return atoi(a.christmas_start) < atoi(b.christmas_start)
            end
        end)
        self.m_tableView:resetListByNumChange(#tbl)
        if self.m_saveCurCellIndex 
            and self.m_saveCurCellIndex <= listSize
            then
            self.m_tableView:moveNextCell(self.m_saveCurCellIndex, true)
        end
    end
    self.m_saveCurCellIndex = nil
end

function ChristmasGiftLibao:canShowLibaoInfo(  )
    return self:getParent():isVisible()
end

function ChristmasGiftLibao:getLibaoViewPath()
    return 'game.activity.ChristmasGift.ChristmasGiftLibaoCell'
end

return ChristmasGiftLibao