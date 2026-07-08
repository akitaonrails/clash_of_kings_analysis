local integrateNewPlayerSigninCell = class("integrateNewPlayerSigninCell",
    function()
        return cc.Layer:create()
    end
)
integrateNewPlayerSigninCell.__index = integrateNewPlayerSigninCell
function integrateNewPlayerSigninCell:create(idx)
    local ret = integrateNewPlayerSigninCell.new()
    Drequire("game.WelfareIntegrate.newPlayerSignin.integrateNewPlayerSigninCell_ui"):create(ret)
    return ret
end

local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")
function integrateNewPlayerSigninCell:refreshCell(info , idx)
    -- dump(info, "integrateNewPlayerSigninCell:refreshCell")
    self.info = info
    for i=1, 5 do
        self.ui["m_pNode"..i]:setVisible(false)
    end
    for i=1, 5 do
        self:createCell(i,info[i])
    end 
    
    local btnTxtId = "180015" --已领取
    local enableGetBtn = false
    if info.day == info.today then 
        btnTxtId = "111052"  --收取物资
        if info.getRewardToday ~= 1 then --可领
            enableGetBtn = true
        end
    elseif info.day > info.today then
        btnTxtId = "111052"
    end
    self.ui.m_rwdBtn:setEnabled(enableGetBtn)
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_rwdBtn, getLang(btnTxtId))
    self.ui.m_pLabelDay:setString(getLang("106036", CC_CMDITOA(info.day)))
end

function integrateNewPlayerSigninCell:createCell( index, cellInfo )
    -- dump(cellInfo, "integrateNewPlayerSigninCell:createCell")
    if cellInfo == nil then
        dump("error1: cell data is nil")
        return
    end

    local valueTable = cellInfo.value
    if valueTable == nil then
        dump("error2: cell valueTable is nil")
        return
    end

    if cellInfo.type == nil or valueTable.id == nil or valueTable.num == nil then
        dump("error3: type or id or num is nil")
        return
    end

    local itemId = tonumber(valueTable.id)
    local itemType = tonumber(cellInfo.type)
    local rewardNum = tonumber(valueTable.num)

    LibaoCommonFunc.createRewardItemInfo(cellInfo, self.ui["m_iconNode"..index], 58, nil, nil, nil, true, false, true)
    self.ui["m_numLabel"..index]:setString(CC_CMDITOA(valueTable.num))
    self.ui["m_pNode"..index]:setVisible(true)
end

function integrateNewPlayerSigninCell:onClickRwdBtn()
    PortActController:call("startGetNewPlayerRD")
    CCSafeNotificationCenter:call("postNotification", "guide_index_change", CCString:create("LUA_UI_integrate_new_reward_get"))
end

function integrateNewPlayerSigninCell:getRewardNode()
    return self.ui.m_rwdBtn
end

return integrateNewPlayerSigninCell