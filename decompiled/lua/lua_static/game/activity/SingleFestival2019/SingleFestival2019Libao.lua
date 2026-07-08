-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-11-09 18:53:54
local superClass = Drequire("game.LiBao.LibaoTabGroupView")
local SingleFestival2019Libao = class("SingleFestival2019Libao", superClass)

function SingleFestival2019Libao:create( firstPageId )  
    local view = SingleFestival2019Libao.new()
    if view:initView() == false then
        return nil
    end

    view:postInitView()
    return view
end

function SingleFestival2019Libao:postInitView(  )
    
    self:hideOldUI()
    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.m_ccbNode:setScale(1)
        self.m_ccbNode:setPosition(cc.p(0,0))

    end
end




function SingleFestival2019Libao:getMgrIns(  )
    local tIns = self.m_mgrIns
    if not tIns then
        tIns = require("game.activity.SingleFestival2019.SingleFestival2019Mgr").getInstance()
        self.m_mgrIns = tIns
    end

    return tIns
end

function SingleFestival2019Libao:hideOldUI(  )
    local t = {
        self.m_TabListNode,
        self.m_switchRoot,
        self.m_split1,
    }

    for _,v in ipairs(t) do
        v:setVisible(false)
    end
end

function SingleFestival2019Libao:initExchangeInfo()
    local list = LiBaoController.getInstance():getGoldExchangeList()
    local show_type = self:getMgrIns():getLibaoShowType()

    local r = table.findAll(list or {},function ( cur )
            return cur.show_type == show_type
        end)

    local r2 = {}
    for _,v in ipairs(r) do
        if not table.find(r2,function ( cur )
            return v.priceGroup == cur.priceGroup
        end) then
            table.insert(r2,v)
        end
    end

    self.tabItemList = {clone(r2)}
    self.groupList = {}
    self.beSortList = {}
end

function SingleFestival2019Libao:canShowLibaoInfo(  )

    return self:getParent():isVisible()
end

return SingleFestival2019Libao