



local  AllianceTipsWithPicView = class("AllianceTipsWithPicView", PopupBaseView)

local WorldMarchDetailUpdateCommand = require("game.command.WorldMarchDetailUpdateCommand")
local Utils = Drequire('game.formationTrain.utils.Utils')

local R = tostring
local resTypeNameMap = {
    [R(AllianceResourceType.SAND_STONE)]  = getLang("164038"),
    [R(AllianceResourceType.DIAMOND_STONE)]  = getLang("164039"),
    [R(AllianceResourceType.MARBLE)]  = getLang("164040"),
    [R(AllianceResourceType.GRANITE)]  = getLang("164041"),
    [R(AllianceResourceType.RANGER_SETTLEMENT)]  = getLang("672223"),
    [R(AllianceResourceType.FORGE_SETTLEMENT)]  = getLang("672224"),
    [R(AllianceResourceType.TAMER_SETTLEMENT)]  = getLang("672225"),
    [R(AllianceResourceType.SAVANT_SETTLEMENT)]  = getLang("672226"),
    [R(AllianceResourceType.DISCIPLE_SETTLEMENT)]  = getLang("672227"),
    [R(AllianceResourceType.EVANGEL_SETTLEMENT)]  = getLang("672228"),
    [R(AllianceResourceType.ALCHEMY_SETTLEMENT)]  = getLang("672229"),
}
function AllianceTipsWithPicView:create(params)
    local ret = AllianceTipsWithPicView.new()
    Drequire("game.AlliancePlayMethod.territoryView.AllianceTipsWithPicView_ui"):create(ret, 2)
    if ret:initView(params) == false then
      return nil
    end
    return ret
end

function AllianceTipsWithPicView:getMarchId(  )
    local marchUuid = ""
    local function func( marchInfo )
        if marchInfo:getProperty("stateType") == MarchStateType.StateOccupy
                and marchInfo:getProperty("endPointIndex") == self.params.cityIndex
        then
            marchUuid = marchInfo:getProperty("uuid")
            return false
        end

        return true
    end
    local handler = self:registerHandler(func)
    WorldController:call("dumpMarchInfosForLua", handler)
    return marchUuid
end


function AllianceTipsWithPicView:initView(params)
    
    CCLoadSprite:call("loadDynamicResourceByName", "worldboss")
    CCLoadSprite:call("loadDynamicResourceByName", "newHero")
     

    self.params = params
    local m_allianceResInfo  = params.m_cityInfo:getProperty("m_allianceResourceTileInfo")  
    local  maxProduction = m_allianceResInfo:getProperty("maxProduction")
    self.resType = m_allianceResInfo:getProperty("type")
    self.level = m_allianceResInfo:getProperty("lv")

    local  lv = getLang("102272",self.level)
    local name = resTypeNameMap[tostring(self.resType)]
    local point = WorldController:call("getPointByIndex", tonumber(params.cityIndex))
    local pos = string.format("%s %s(X:%d,Y:%d)",lv,name,point.x, point.y)
    self.ui.m_nameAndLevelText:setString(pos)
     
    self.ui.m_capLabel:setString(getLang("108870",""))
    --self.resType =  
    self.ui.m_icon:setVisible(false)
   -- 108869
    self.ui.m_capText:setString(maxProduction)
    self.ui.m_capText:setPositionX(self.ui.m_capText:getPositionX() - 40)


    local speed = tonumber(self.params.detailData.spd or 0) * 3600
    self.ui.m_speedText:setString(getLang("108869",speed))


    self.m_scrollView = Utils.createScrollView(self.ui.m_listContainer)


    local function touchHandle(eventType, x, y )
		if isTouchInside(self.ui.touchLayer, x, y)  then
			return 
		end 
		if isTouchInside(self.ui.m_closeLayer, x, y)  then
			Dprint("touchHandle")
			if eventType == "began" then
				return true
			elseif eventType == "moved" then
			
			else
				
				PopupViewController:call("removePopupView", self)
			end
		end 
	end
	self.ui.m_closeLayer:registerScriptTouchHandler(touchHandle)
	self.ui.m_closeLayer:setTouchEnabled(true)
	self.ui.m_closeLayer:setSwallowsTouches(false)
    return true;
end

function AllianceTipsWithPicView:onEnter()
    -- body
    registerScriptObserver(self, self.onMarchDetail, 'GET_MARCH_DETAIL_UPDATE_COMMAND')
    local marchId = self:getMarchId()
    if not string.isNilOrEmpty(marchId) then
        local cmd = WorldMarchDetailUpdateCommand:create(marchId)
		cmd:send()
    end
end

function AllianceTipsWithPicView:onExit()
    -- body
    unregisterScriptObserver(self, 'GET_MARCH_DETAIL_UPDATE_COMMAND')
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end
function AllianceTipsWithPicView:onMarchDetail(ref)
    -- 部队详情
    if ref == nil then
		return
	end
    -- copy code
	ref = dictToLuaTable(ref)
	if ref == nil then
		return
	end

	local data = {}
    self.soldiersNum = 0
	if ref.petDragon ~= nil then
		local tbl = ref.petDragon
		tbl.type = "dragon"
		data[#data + 1] = tbl
	end

	if ref.newGeneral ~= nil then
		local tbl = ref.newGeneral
		tbl.type = "newGeneral"
		data[#data + 1] = tbl
	end

	if ref.soldiers ~= nil then
		local tbl = ref.soldiers
		for i=1,#tbl do
			local subTbl = tbl[i]
			subTbl.type = "soldier"
			data[#data + 1] = subTbl
            self.soldiersNum = self.soldiersNum + subTbl.count
		end
	end
   
    if self.m_scrollView ~= nil then
		self.m_scrollView:getContainer():removeAllChildren()
		local cH = self.ui.m_listContainer:getContentSize().height
	    local height = 0
	    local x = 0
	    local mainNode = cc.Node:create();
	    for i=1,#data do
	    	local dict = luaToDict(data[i])
	    	local cell = ResourceTroopInfo:call("create", dict)
	    	mainNode:addChild(cell)
	    	if i % 2 == 1 then
		    	height = height + 150
		    	x = 25
		    else
		    	x = 275
		    end
	    	cell:setPosition(cc.p(x, 0 - height))
		end

	    self.m_scrollView:addChild(mainNode);
	    mainNode:setPosition(cc.p(0, height))
	    self.m_scrollView:setContentSize(CCSize(self.ui.m_listContainer:getContentSize().width,height))
	    self.m_scrollView:setContentOffset(CCPoint(0, cH - height))
    end

	Dprint("@@@@")
end

return AllianceTipsWithPicView