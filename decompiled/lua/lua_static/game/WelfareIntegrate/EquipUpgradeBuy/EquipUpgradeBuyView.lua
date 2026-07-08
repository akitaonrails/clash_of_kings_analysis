-- @Author:fenghaibin 
-- @Date: 2021-04-16
-- @Description: 装备狂欢特惠 主页面

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local superClass = require("game.WelfareIntegrate.FormationBuy.FormationBuyView")
local EquipUpgradeBuyView = class("EquipUpgradeBuyView", superClass)

function EquipUpgradeBuyView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.EquipUpgradeBuy.EquipUpgradeBuyMgr").getInstance()
    end
    return self.m_mgrIns
end

function EquipUpgradeBuyView:initStaticTxt()
    local staticTextArr = {
		{self.ui.m_headTxt,getLang('52122104') },    -- 52122104=立即获得
		{self.ui.m_midTxt,getLang('52122108') },     -- 52122108=购买后，完成任务解锁额外奖励
		{self.ui.m_bottomDes1,getLang('52122109') }, -- 52122109=本活动不参与任何其他充值活动
        {self.ui.m_taskDesTxt,getLang('52122128') }, -- 52122128=消耗古老的图纸等行为获得积分
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
end

function EquipUpgradeBuyView:getBuyNode(rwdData)
    local _node = Drequire('game.WelfareIntegrate.EquipUpgradeBuy.EquipUpgradeBuyNode'):create(rwdData)
    return _node
end

function EquipUpgradeBuyView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.WelfareIntegrate.EquipUpgradeBuy.EquipUpgradeBuyCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "FormationBuyCell")
end

return EquipUpgradeBuyView