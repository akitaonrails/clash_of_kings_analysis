-- @Author:fenghaibin 
-- @Date: 2021-05-21
-- @Description: 宝石狂欢特惠 主页面

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local superClass = require("game.WelfareIntegrate.FormationBuy.FormationBuyView")
local GemCarnivalBuyView = class("GemCarnivalBuyView", superClass)

function GemCarnivalBuyView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.WelfareIntegrate.GemCarnivalBuy.GemCarnivalBuyMgr").getInstance()
    end
    return self.m_mgrIns
end

function GemCarnivalBuyView:initStaticTxt()
    local staticTextArr = {
		{self.ui.m_headTxt,getLang('52122104') },    -- 52122104=立即获得
		{self.ui.m_midTxt,getLang('52122108') },     -- 52122108=购买后，完成任务解锁额外奖励
		{self.ui.m_bottomDes1,getLang('52122109') }, -- 52122109=本活动不参与任何其他充值活动
        {self.ui.m_taskDesTxt,getLang('52122138') }, -- 52122138=消耗鹤嘴锄等行为获得积分
	}
	for _,v in ipairs(staticTextArr) do
		v[1]:setString(v[2])
	end
end

function GemCarnivalBuyView:getBuyNode(rwdData)
    local _node = Drequire('game.WelfareIntegrate.GemCarnivalBuy.GemCarnivalBuyNode'):create(rwdData)
    return _node
end

function GemCarnivalBuyView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.WelfareIntegrate.GemCarnivalBuy.GemCarnivalBuyCell", 
		cc.SCROLLVIEW_DIRECTION_VERTICAL, 
        5, "FormationBuyCell")
end

return GemCarnivalBuyView