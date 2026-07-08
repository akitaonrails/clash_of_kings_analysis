-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2020-02-20 22:08:40
local superClass = Drequire("game.LiBao.LibaoTabGroupView")
local BlackFriday2019Libao = class("BlackFriday2019Libao", superClass)

function BlackFriday2019Libao:create( firstPageId )  
    local view = BlackFriday2019Libao.new()
    if view:initView() == false then
        return nil
    end

    view:postInitView()
    return view
end

function BlackFriday2019Libao:postInitView(  )
    
    self:hideOldUI()
    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.m_ccbNode:setScale(1)
        self.m_ccbNode:setPosition(cc.p(0,0))

    end
end




function BlackFriday2019Libao:getMgrIns(  )
    local tIns = self.m_mgrIns
    if not tIns then
        tIns = require("game.activity.BlackFriday2019.BlackFriday2019Mgr").getInstance()
        self.m_mgrIns = tIns
    end

    return tIns
end

function BlackFriday2019Libao:hideOldUI(  )
    local t = {
        self.m_TabListNode,
        self.m_switchRoot,
        self.m_split1,
    }

    for _,v in ipairs(t) do
        v:setVisible(false)
    end
end

function BlackFriday2019Libao:initExchangeInfo()
    local list = LiBaoController.getInstance():getGoldExchangeList()
    local show_type = self:getMgrIns():getLibaoShowType()

    local r = table.findAll(list or {},function ( cur )
            return cur.show_type == show_type
        end)

    if #r == 0 then
        -- utils.flyHint( 'no libao of show_type ' .. show_type )
    end

    -- assert(not table.isNilOrEmpty( r ),"can not find libao for show_type " .. show_type)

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

function BlackFriday2019Libao:canShowLibaoInfo(  )

    return self:getParent():isVisible()
end

return BlackFriday2019Libao