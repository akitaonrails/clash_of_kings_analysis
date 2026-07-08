-- @Author:fenghaibin 
-- @Date: 2021-09-29
-- @Description: 山姆会员活动 预览页面

local SamMemberPreView = class("SamMemberPreView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function SamMemberPreView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SamMemberPreView.ccbi",0,nil,true,
    {"onClickClose"})
	self:initView()
end

function SamMemberPreView:initView()
    self:registerTouchFuncs()
    self:initTableView()

    -- 9461377=所有商品预览
    self.ui.m_labelTitle:setString(getLang('9461377'))

    local _temp = {
        {title = "60000011", icon = "PlayerInsignia_stone", },
        {title = "60000012", icon = "PlayerInsignia_Silver", },
        {title = "60000013", icon = "PlayerInsignia_Gold", },
    }
    local allLocalData = self:getMgrIns():getLocalShopData()
    local tableData = {}
    local countPowerTbl = {}
    if not table.isNilOrEmpty(allLocalData) then
        for i = 3, 1, -1 do
            local _countPower = 0
            local curShopData = self:getMgrIns():getShopDataByIndex(i)
            if not table.isNilOrEmpty(curShopData) then
                -- _temp[i].shopId = curShopData.shopId
                table.insert(tableData, _temp[i])
                for k, v in ipairs(allLocalData) do
                    if v.shop_id == curShopData.shopId then
                        table.insert(tableData, v)
                        _countPower = _countPower + atoi(v.power)
                    end
                end
            end
            countPowerTbl[curShopData.shopId] = _countPower
        end
    end

    for _, data in ipairs(tableData) do
        if data.shop_id then
            data.rate = atoi(data.power) / (countPowerTbl[data.shop_id]) * 100
        end
    end

    self.v_data = tableData
    self:setTableViewDataSource("m_contentTable", tableData)
end

function SamMemberPreView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.SamMember.SamMemberMgr").getInstance()
    end
    return self.m_mgrIns
end

function SamMemberPreView:onCleanup()
end

function SamMemberPreView:onEnter()
end

function SamMemberPreView:onExit()
end


function SamMemberPreView:onClickClose()
    PopupViewController:call("removePopupView", self)
end

function SamMemberPreView:onTouchBegan(x, y)
    self.touchedInView = true
    return true
end

function SamMemberPreView:onTouchMoved(x, y)
    self.touchedInView = false
end

function SamMemberPreView:onTouchEnded(x, y)
    if self.touchedInView and not touchInside(self.ui.m_sprBg, x, y) then 
        self:onClickClose()
    end
end

function SamMemberPreView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.activity.SamMember.SamMemberPreViewCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "SamMemberPreViewCell")
end

function SamMemberPreView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function SamMemberPreView:cellSizeForTable(tab, idx)
    if self.v_data and self.v_data[idx+1].title then
        return 560,60
    else
        return 560,100
    end
end

return SamMemberPreView