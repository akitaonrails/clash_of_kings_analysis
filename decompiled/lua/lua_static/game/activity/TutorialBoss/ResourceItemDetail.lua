-- @Author: yanwei
-- @Date: 2022-08-09 18:46:59
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-08-09 18:46:59
-- 道具矿 详情
local ResourceItemDetail = class('ResourceItemDetail', PopupBaseView)
local WorldMarchDetailUpdateCommand = require("game.command.WorldMarchDetailUpdateCommand")
local Utils = Drequire('game.formationTrain.utils.Utils')

function ResourceItemDetail:create(cityIndex, detailData)
    local view = ResourceItemDetail.new()
    CCBLoadFile("ResourceItemDetail", view)
    if view:initView(cityIndex, detailData) then
        return view
    end
end

function ResourceItemDetail:initView(cityIndex, detailData)
    if not self:init(true, 1) then
        return false
    end
    registerNodeEventHandler(self)
    registerTouchHandler(self)

    self.m_cityIndex = cityIndex
    self.m_detailData = detailData
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    self.m_cityInfo = cityInfo
    local luaMap = cityInfo:call("getLuaMap")
    self.m_luaMap = luaMap
    local configId = luaMap.configId
    self.m_resourceCfg = CCCommonUtilsForLua:getPropDictByIdGroup('field_resource', configId)
    local itemId = self.m_resourceCfg.good_id

    self.m_scrollView = Utils.createScrollView(self.m_nodeList)

    local totalNum = tonumber(self.m_resourceCfg.num)
    local totalTime = tonumber(self.m_resourceCfg.time)
    self.m_icon:removeAllChildren()
    CCCommonUtilsForLua:createGoodsIcon(itemId, self.m_icon, cc.size(30, 30))
    self.m_icon:removeChildByTag(GOODS_BG_TAG)
    local point = WorldController:call("getPointByIndex", tonumber(cityIndex))
    self.m_lblTitle:setString(table.concat({getLang(self.m_resourceCfg.name), '(', point.x, ',', point.y ,')'}))
    self.m_capLabel:setString(getLang('108870', '')) --108870=总量：{0}
    self.m_capText:setString(CC_CMDITOA(totalNum))
    local speed = string.format('%d', totalNum/totalTime*3600)
    self.m_speedText:setString(getLang('108869', CC_CMDITOA(speed)))--108869=采集速度：{0}/h
    self.m_lblGot:setString(getLang('108868', '0')) --108868=已采集：{0}
    self.m_troopTitleText:setString(getLang('108638'))

    self.m_entry = scheduleLuaScriptFunc(self, self.updateResource)
    return true
end

function ResourceItemDetail:updateView()
    -- body
end

function ResourceItemDetail:updateResource()
    local remainNum = tonumber(self.m_detailData.tq) or 0 --采集开始剩余量 
	local collectTime = tonumber(self.m_detailData.sdt) or 0 --采集开始时间
    local collected = tonumber(self.m_detailData.collected) or 0 --当前已采集
    collectTime = collectTime/1000
    local totalNum = tonumber(self.m_resourceCfg.num)
    local totalTime = tonumber(self.m_resourceCfg.time)
    local speed = totalNum/totalTime
    local nowTime = getTimeStamp()
    local dt = nowTime-collectTime
    local num = speed*dt
    num = math.min(num, remainNum)
    self.m_lblGot:setString(getLang('108868', CC_CMDITOA(collected+num)))
    if num>=remainNum then
        if self.m_entry then
            unscheduleLuaScriptFunc(self.m_entry)
            self.m_entry = nil
        end
    end
end

function ResourceItemDetail:getMarchId(  )
    local marchUuid = ""
    local function func( marchInfo )
        if marchInfo:getProperty("stateType") == MarchStateType.StateOccupy
                and marchInfo:getProperty("endPointIndex") == self.m_cityIndex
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

function ResourceItemDetail:onTouchBegan(x, y)
    if not isTouchInsideVis(self.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function ResourceItemDetail:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    self:onClickClose()
end

function ResourceItemDetail:onClickClose()
    self:call('closeSelf')
end

function ResourceItemDetail:onMarchDetail(ref)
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
		local cH = self.m_nodeList:getContentSize().height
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
	    self.m_scrollView:setContentSize(CCSize(self.m_nodeList:getContentSize().width,height))
	    self.m_scrollView:setContentOffset(CCPoint(0, cH - height))
    end
end

function ResourceItemDetail:onEnter()
    -- body
    registerScriptObserver(self, self.onMarchDetail, 'GET_MARCH_DETAIL_UPDATE_COMMAND')
    local marchId = self:getMarchId()
    if not string.isNilOrEmpty(marchId) then
        local cmd = WorldMarchDetailUpdateCommand:create(marchId)
		cmd:send()
    end
end

function ResourceItemDetail:onExit()
    -- body
    unregisterScriptObserver(self, 'GET_MARCH_DETAIL_UPDATE_COMMAND')
    if self.m_entry then
        unscheduleLuaScriptFunc(self.m_entry)
        self.m_entry = nil
    end
end

return ResourceItemDetail