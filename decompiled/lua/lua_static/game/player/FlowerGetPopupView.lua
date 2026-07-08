
local FlowerGetPopupView = class("FlowerGetPopupView", function()
    return PopupBaseView:create()
end)

function FlowerGetPopupView:create(tbl)
    local view = FlowerGetPopupView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "FlowerRank_face")
    Drequire("game.player.FlowerGetPopupView_ui"):create(view, 0)
    if view:initView(tbl) == false then
        return nil
    end
    return view
end


--"tbl" = {
--	"pushList" = {
--	1 = {
--	"count" = "15"
--	"isSend" = "0"
--	"itemID" = "210106"
--	"name" = "peng"
--	"targetName" = "ヾ卖萌的杀手"
--	"time" = "1525423684"
--	"uid" = }
--	}
--}
--}

function FlowerGetPopupView:initView(tbl)
	-- body

	self:setName("FlowerGetPopupView")
	if tbl and tbl.pushList and #tbl.pushList <= 0 then
		return false
	end

	CCCommonUtilsForLua:setButtonTitle(self.ui.m_detailButton, getLang("115331"))

	-- self.showData = tbl.params.pushList
	self.showData = tbl.pushList
	 --dump(self.showData,"@@ FlowerGetPopupView")

	 --self.showData = {[1]=1,[2]=2,[3]=3}

	self.ui:setTableViewDataSource("m_listTableView", self.showData)

	self:initParticel()

 	return true

end


function FlowerGetPopupView:initParticel()
	local resName = "xianhuajie_1"
	local particle = ParticleController:call("createParticle", resName)
	particle:setPosition(cc.p(0,0))
	self.ui.m_pPar1:addChild(particle)

	resName = "xianhuajie_2"
	particle = ParticleController:call("createParticle", resName)
	particle:setPosition(cc.p(0,0))
	self.ui.m_pPar2:addChild(particle)

	resName = "xianhuajie_3"
	particle = ParticleController:call("createParticle", resName)
	particle:setPosition(cc.p(0,0))
	self.ui.m_pPar3:addChild(particle)
end

function FlowerGetPopupView:onEnter( )
end

function FlowerGetPopupView:onExit( )
end

function  FlowerGetPopupView:onCloseButtonClick(pSender, event)
	-- body
	PopupViewController:call("goBackPopupView")
end

function  FlowerGetPopupView:onDetailButtonClick(pSender, event)

	PopupViewController:call("goBackPopupView")
	-- body
	GeneralManager:call("getInstance"):setProperty("NewFlowerMsg", false)

	local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	local recordView = Drequire("game.player.FlowerRecordView"):create(uid)
	PopupViewController:addPopupView(recordView)
end



return FlowerGetPopupView