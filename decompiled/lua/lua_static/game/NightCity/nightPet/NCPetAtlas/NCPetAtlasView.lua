--魔宠图鉴
local NCPetAtlasView = class("NCPetAtlasView", function( )
	  return PopupBaseView:create()
end)

function  NCPetAtlasView:ctor()
   self.ctrl = require("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasCtl").getInstance()
end

function NCPetAtlasView:create()
	local view = NCPetAtlasView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "NCPetAtlas_face")
	CCLoadSprite:call("loadDynamicResourceByName", "NightPetIcon_face")
	
	Drequire("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasView_ui"):create(view, 1)
    if view:initNode() then return view end
end

function NCPetAtlasView:initNode( )
	--self:test()
	--self:refreshUI()
	self.ui.m_titleTxt:setString((getLang("52237445")))
	self.ui.m_listTableView:registerScriptHandler(function(tab, cell) self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
    return true
end
function NCPetAtlasView:test()
	for i,v in ipairs(self.ctrl.fettersId) do
		local data =  {petStatus = {},effectStatus = {}}
		local config = self.ctrl.fettersConfig[v]
		local petIds = ""
		for j,id in ipairs(config.pet_id ) do
			local activite = j ==1 and 0 or 1
			data.petStatus[id] = activite
			local format = j == #config.pet_id and "" or ";"
			petIds = petIds..id..format
		end
		for i=1,3 do
			local activite = i ==1 and 1 or 0
			data.effectStatus[tostring(i)] = {isActive = 1,activePetId = petIds}
		end
		data.id = v
		self.ctrl.fettersList[v] = data
	end
	
end
function NCPetAtlasView:tableCellTouched(tab, cell)
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	if cell then
        local idx = cell:getIdx() + 1
        local view = Drequire("game.NightCity.nightPet.NCPetAtlas.NCPetAtlasDetailView"):create(self.ctrl.fettersId[idx])
        PopupViewController:addPopupView(view)
    end
end
function NCPetAtlasView:refreshUI()
	local offest = self.ui.m_listTableView:getContentOffset()
    self.ui:setTableViewDataSource("m_listTableView",self.ctrl.fettersId)
    if offest.y <= 0 then
       self.ui.m_listTableView:setContentOffset(cc.p(offest.x,offest.y))
    end
end

function NCPetAtlasView:onEnter( )
	
	self.ctrl:reqData()
	registerScriptObserver(self, self.refreshUI, "NCPetAtlas_refresh")
end
function NCPetAtlasView:onExit( )
    unregisterScriptObserver(self, "NCPetAtlas_refresh")
end
function  NCPetAtlasView:onClickBtnPetList()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	--前往魔宠列表
    local view = Drequire('game.NightCity.nightPet.view.NCPetListView'):create()
    PopupViewController:addPopupInView(view)
	
end
function NCPetAtlasView:onClickHelp()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52237452"),{title = getLang("52237451")})
	PopupViewController:addPopupView(view)
	
end
return NCPetAtlasView