-- 文明皮肤切换view
local CivilizationSkinChangeView = class("CivilizationSkinChangeView",
	function()
		return PopupBaseView:create()
	end
)
CivilizationSkinChangeView.__index = CivilizationSkinChangeView

function CivilizationSkinChangeView:create()
	local view = CivilizationSkinChangeView.new()
	Drequire("game.civilization.SkinChange.CivilizationSkinChangeView_ui"):create(view, 0)
	if view:initView() then
		return view
	else
		return nil
	end
end

function CivilizationSkinChangeView:initView()
	self:getCivSkinItemData()
	return true
end

function CivilizationSkinChangeView:getCivSkinItemData()
	self.m_itemData = {}
	local data = {}
    local xmlData = CCCommonUtilsForLua:getGroupByKey("civi_skin_replace")
    if xmlData then
        for k,v in pairs(xmlData) do
			local oneData = v
			v.num = 0
			local tinfo = ToolController:call("getToolInfoForLua", atoi(v.itemId))
			if nil ~= tinfo then
				v.num = tinfo:call("getCNT")
			end
			v.name = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", v.itemId, "name")
            v.desc = CCCommonUtilsForLua:call("getPropByIdGroup", "goods", v.itemId, "description")

			if data[atoi(v.civType)] == nil then
				data[atoi(v.civType)] = {}
			end
			table.insert( data[atoi(v.civType)], #data[atoi(v.civType)] + 1, oneData )
        end
	end
	for k, v in pairs(data) do 
		local oneData = {}
		oneData.titleName = self:getCivilizationNameByType(atoi(v[1].civType))
		oneData.itemList = v 
		table.insert(self.m_itemData, #self.m_itemData + 1, oneData)
	end
	self.ui:setTableViewDataSource("m_listTableView", self.m_itemData)
	-- dump(self.m_itemData, "CivilizationSkinChangeView:getCivSkinItemData", 10)
end

function CivilizationSkinChangeView:getCivilizationNameByType(type)
    -- RACE_TYPE_LONG_YI = 1   --龙裔文明
    -- RACE_TYPE_WEI_JING = 2  --维京文明 
    -- RACE_TYPE_DA_HE = 3     --大和文明
    -- RACE_TYPE_HUA_XIA = 4   --华夏文明
    -- RACE_TYPE_ARAB = 5      --阿拉伯文明
    local civilizationNameArr = {
        "5530004" , "5530006", "5530005", "5530137", "670427"
    }
    return getLang(civilizationNameArr[tonumber(type)]) or ""
end

function CivilizationSkinChangeView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.getCivSkinItemData, "MsgCivilizationSkinChangeBuyItem")
end

function CivilizationSkinChangeView:onExit()
	unregisterScriptObserver(self, "MsgCivilizationSkinChangeBuyItem")
end

function CivilizationSkinChangeView:cellSizeForTable(tbl,idx)
    local wid = 620
    local hei = 50
    local offY = 120
    local cellData = self.m_itemData[idx+1].itemList
    local column = #cellData or 0
    hei = hei + offY * column
    return wid,hei
end

function CivilizationSkinChangeView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

return CivilizationSkinChangeView
