-- @Author: tangwen
-- @Date:   2019-07-03 17:08:03
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-08-15 16:17:40
local AnniversaryLibaoMgr = class("AnniversaryLibaoMgr")

local Ani_Year = 5

local _instance = nil
function AnniversaryLibaoMgr.getInstance(ani_year)
    ani_year = ani_year or Ani_Year
    if _instance == nil then
        _instance = AnniversaryLibaoMgr.new(ani_year)
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function AnniversaryLibaoMgr:ctor(ani_year)
    self.m_curAniYear = ani_year
end

function AnniversaryLibaoMgr:isOpen(  )
    return not table.isNilOrEmpty(self:getSpecLibao())
end

function AnniversaryLibaoMgr:purge()
    _instance = nil
end

function AnniversaryLibaoMgr:getSpecLibaoShowType(  )
    if self.m_curAniYear == 5 then
        return "249"
    end

    return "249"
end

function AnniversaryLibaoMgr:getLogoPng(  )
    if self.m_curAniYear == 5 then
        return "fifth_ani_logo.png"
    end

    return "fifth_ani_logo.png"
end

function AnniversaryLibaoMgr:getSpecLibao(  )
    local all_libao = LiBaoController.getInstance():getGoldExchangeList()
    if not table.isNilOrEmpty(all_libao) then
        local speType = self:getSpecLibaoShowType()
        local res = table.findAll(all_libao,function ( cur )
            return not string.isNilOrEmpty(cur.show_type) and cur.show_type == speType
        end)

        local sort_ex = LiBaoController.getInstance():getSortExchangeList()
        if table.isNilOrEmpty(sort_ex) then
            return nil
        end

        local r = {}
        for i,v in ipairs(sort_ex) do
            local lb = table.find(res,function ( cur )
                return v == cur.id
            end)

            if lb then
                table.insert(r,lb)
            end
        end

        return r
    end
    return nil
end

function AnniversaryLibaoMgr:showAniLiBaoView()
    local path = "game.LiBao.AnniversaryLibao.AnniversaryLibaoView"
    local view = Drequire(path):create()
    PopupViewController:addPopupView(view)
end

function AnniversaryLibaoMgr:onPaymentBack(  )
end

return AnniversaryLibaoMgr