-- @Author: tangwen
-- @Date:   2019-11-19 16:19:28
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-01-14 16:55:34
local superClass = Drequire("game.LiBao.LibaoTabGroupView")
local LibaoPusherLibaoPart = class("LibaoPusherLibaoPart", superClass)
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()

function LibaoPusherLibaoPart:create( libaoIds )  
    local view = LibaoPusherLibaoPart.new()
    view.m_libaoIds = libaoIds
    if view:initView() == false then
        return nil
    end

    view:postInitView()
    return view
end

function LibaoPusherLibaoPart:abandonCellUpdateFunc(  )
    return false
end

function LibaoPusherLibaoPart:onTouchBegan(x, y)
    return false
end

function LibaoPusherLibaoPart:postInitView(  )
    
    self:hideOldUI()
    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.m_ccbNode:setScale(1.4)
        self.m_ccbNode:setPosition(cc.p(0,160))
    end

    self:call("setModelLayerDisplay", false)
end

function LibaoPusherLibaoPart:hideOldUI(  )
    local t = {
        self.m_TabListNode,
        self.m_switchRoot,
        self.m_split1,
        self.m_maintitleNode,
        self.m_bg,
    }

    for _,v in ipairs(t) do
        v:setVisible(false)
    end
end

function LibaoPusherLibaoPart:initExchangeInfo()
    local libaoIns = LiBaoController.getInstance()
    local list = libaoIns:getGoldExchangeList()

    local r = {}
    for _,v in ipairs(self.m_libaoIds or {}) do
        local libaoData = list[v]
        if libaoIns:canBuyLibao(libaoData) then
            table.insert(r, libaoData)
        end
    end
    local mgrIns = require("game.LiBao.LibaoPusher.LibaoPusherMgr").getInstance()
    local arrs = libaoIns:getGoldExchangeArray()

    for _,v in ipairs(r) do
        local st = mgrIns:getSavedTime(v.id)
        if st > 0 then
            v.time = 0
            v.serverTimeFlag = true
            v['end'] = mgrIns:getSavedTime(v.id)
            local ti = libaoIns:getGoldExchangeItemByIdCpp(v.id)
            if ti then
                ti:setProperty("bought", false)
            end
        end
    end

    -- 改为合并礼包通用方法
    local r2 = ModifyLibaoMgrInst:_mergeGroupData(r)

    self.tabItemList = {clone(r2)}

    self.groupList = {}
    self.beSortList = {}
end

return LibaoPusherLibaoPart