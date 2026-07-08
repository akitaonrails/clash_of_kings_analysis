

local SkyCityOrnamentLevelInfo = class("SkyCityOrnamentLevelInfo",
function()
    return PopupBaseView:create()
end
)


function SkyCityOrnamentLevelInfo:create(ornamentId, data)
    local view = SkyCityOrnamentLevelInfo.new()
    Drequire("game.SkyCity.Ornament.SkyCityOrnamentLevelInfo_ui"):create(view, 0)
	if view:initView(ornamentId, data) == false then
		return nil
	end
  	return view
end

function SkyCityOrnamentLevelInfo:initView(ornamentId, odata)
    self.ctl = require("game.SkyCity.Ornament.SkyCityOrnamentController").getInstance()

    local config = self.ctl:findConfigById(ornamentId)
    self.ui.m_title:setString(getLang(config.name))
    self.ui.m_des:setString(getLang("52679935", getLang(config.name)))

    self.ui.m_name:setString(getLang("52630018"))
    self.ui.m_value:setString(getLang("52679937"))

    local data = self.ctl:getAllLevelConfig()
    local rel = {}
    for _, v in pairs(data) do
        local d = {}
        d.level = v.level
        d.honor = v.honor
        d.curLevel = odata.level
        table.insert(rel, d)
    end
    table.sort(rel, function(a, b)
        return atoi(a.level) < atoi(b.level)
    end)

    rel = self:split_table(rel,tonumber(config.max_level))

    self.ui:setTableViewDataSource("m_list", rel)

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    return true
end

function SkyCityOrnamentLevelInfo:split_table(input_table, size)
    local splitted = {}

    local max = math.min(#input_table,size)
    for i = 1, max do
        table.insert(splitted, input_table[i])
    end
    return splitted
end

function SkyCityOrnamentLevelInfo:onCloseClick()
    self:call("closeSelf")
end

function SkyCityOrnamentLevelInfo:onTouchBegan( x,y )
    if touchInside(self.ui.m_touchLayer, x, y) then
        self.onTouch = true
    else
        self.onTouch = false
    end
    return true
end
function SkyCityOrnamentLevelInfo:onTouchMoved( x,y )
    
end
function SkyCityOrnamentLevelInfo:onTouchEnded( x,y )
    if (not touchInside(self.ui.m_touchLayer, x, y)) and (not self.onTouch) then
        self:call("closeSelf")
    end
end
return SkyCityOrnamentLevelInfo