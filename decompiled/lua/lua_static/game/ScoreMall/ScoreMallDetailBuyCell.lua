-- @Author:fenghaibin 
-- @Date: 2021-04-09
-- @Description: 积分详情 购买记录

local ScoreMallDetailBuyCell = class("ScoreMallDetailBuyCell", cc.TableViewCell)
function ScoreMallDetailBuyCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ScoreMallDetailBuyCell.ccbi",0,nil,true)
end

function ScoreMallDetailBuyCell:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.ScoreMall.ScoreMallMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ScoreMallDetailBuyCell:refreshCell( info, idx )
    self.idx = idx
    local date = os.date("!%Y%m%d",tonumber(info.time)/1000)
    self.ui.m_time:setString(date)
    local itemData = string.split(info.targetId, ';')
    local name = luaXmlController:getPropByIdGroup("goods", itemData[1], "name")
    -- 150332=兑换
    -- 3200096={0}个
    local txt = table.concat({getLang('150332'), getLang(name)})
    if atoi(itemData[2]) > 1 then
        txt = table.concat({txt, getLang('3200096', itemData[2])})
    end
    self.ui.m_itemName:setString(txt)
    self.ui.m_num:setString(info.buyNum)
end

return ScoreMallDetailBuyCell