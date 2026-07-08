

local SkyCityOrnamentFilterLayer = class("SkyCityOrnamentFilterLayer", cc.Node)


function SkyCityOrnamentFilterLayer:create()
    local view = SkyCityOrnamentFilterLayer.new()
    Drequire("game.SkyCity.Bag.SkyCityOrnamentFilterLayer_ui"):create(view, 0)
	if view:initView() == false then
		return nil
	end
  	return view
end

function SkyCityOrnamentFilterLayer:initView()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("52248118"))

    self.ui.m_sourceNodeLabel:setString(getLang("672591"))
    self.ui.m_qualityNodeLabel:setString(getLang("672592"))
    self.ui.m_sortNodeLabel:setString(getLang("672593"))

    self:initConfig()
    
    return true
end

function SkyCityOrnamentFilterLayer:initConfig()
    self.filterData = {}

    local sortData = {}
    sortData[1] = {}
    sortData[1].key = "place"
    sortData[1].lang = "52679971"
    sortData[2] = {}
    sortData[2].key = "createTime"
    sortData[2].lang = "672588"
    sortData[3] = {}
    sortData[3].key = "honor"
    sortData[3].lang = "672589"
    sortData[4] = {}
    sortData[4].key = "quality"
    sortData[4].lang = "672590"

    local group = {}
    group.nodes = {}
    for k, v in pairs(sortData) do
        self.filterData[v.key] = k==1
        local node = Drequire("game.SkyCity.Bag.SkyCityOrnamentFilterCheckBox"):create(v.key, self.filterData, v.lang)
        node:setPositionY(k*-42)
        node.isRadio = true
        self.ui.m_sortNode:addChild(node)
        table.insert(group.nodes, node)
        node.group = group
    end

    --品质
    local ctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()
    for index = 1, 5 do
        self.filterData["quality"..index] = true
        local lang = ctl:getOrnamentNameByQuality(index)
        local node = Drequire("game.SkyCity.Bag.SkyCityOrnamentFilterCheckBox"):create("quality"..index, self.filterData, lang)
        node:setPositionY(index*-42)
        self.ui.m_qualityNode:addChild(node)
    end

    --来源选项
    local sources = CCCommonUtilsForLua:call("getPropByIdGroup","data_config", "skycity_ornament","source_des") or ""
    -- local sources = "9900805;5502226;5502235"
    if sources ~= "" then 
        local srcs = string.split(sources, ";")
        for k, v in pairs(srcs) do
            self.filterData[v] = true --对应的来源
    
            local node = Drequire("game.SkyCity.Bag.SkyCityOrnamentFilterCheckBox"):create(v, self.filterData, v)
            node:setPositionY(k*-42)
            self.ui.m_sourceNode:addChild(node)
        end
    end
end

function SkyCityOrnamentFilterLayer:setData(allData, callback)
    self.allData = allData
    self.callback = callback
end

function SkyCityOrnamentFilterLayer:onOkClick()
    self:setVisible(false)
    self:sortData()    
end

function SkyCityOrnamentFilterLayer:sortData()
    if self.allData == nil then return end
    local rel = {}
    for k, v in pairs(self.allData) do
        for kn, vn in pairs(v) do
            if self.filterData["quality"..vn.config.quality] and self.filterData[vn.config.source_des] then 
                table.insert(rel, vn)
            end
        end
    end

    table.sort(rel, function(a, b)
        if self.filterData["place"] then 
            local ai = -1
            local bi = -1
            if a.landIndex ~= nil and a.landIndex > 0 then 
                ai = -1 * atoi(a.config.quality)
            else
                ai = -1000 * atoi(a.config.quality) - atoi(a.level)
            end
            if b.landIndex ~= nil and b.landIndex > 0 then 
                bi = -1 * atoi(b.config.quality)
            else
                bi = -1000 * atoi(b.config.quality) - atoi(b.level)
            end
            
            -- if ai == bi then 
            --     return atoi(a.level) > atoi(b.level)
            -- end
            return ai < bi
        end

        if self.filterData["createTime"] then 
            return atoi(a.createTime) > atoi(b.createTime)
        end
        if self.filterData["honor"] then 
            return atoi(a.level) > atoi(b.level)
        end
        if self.filterData["quality"] then 
            return atoi(a.config.quality) > atoi(b.config.quality)
        end
    end)

    -- dump(rel)
    if self.callback then 
        self.callback(rel)
    end
end

function SkyCityOrnamentFilterLayer:onBgClick()
    self:setVisible(false)
end

return SkyCityOrnamentFilterLayer