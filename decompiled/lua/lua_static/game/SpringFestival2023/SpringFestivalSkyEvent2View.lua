----春节主题页2023 事件界面
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local  SpringFestival2023Ctl = require("game.SpringFestival2023.SpringFestival2023Ctl").getInstance()

local SpringFestivalSkyEvent2View = class("SpringFestivalSkyEvent2View",
    function ( )
        return PopupBaseView:create()
    end)

    SpringFestivalSkyEvent2View.__index = SpringFestivalSkyEvent2View
function SpringFestivalSkyEvent2View:create(data)
    local config =  SpringFestival2023Ctl:getConfig()
    local ret = config:checkUseNewActCfg()
    local view = SpringFestivalSkyEvent2View.new()
    utils.getExtendClass( "Template_ui" ):create(view,"SpringFestivalSkyEvent2View.ccbi",0,nil,true,{"onCloseButtonClick"})
    if view:initView(data) then
       return view
    end
end

function SpringFestivalSkyEvent2View:initView(data)
    registerTouchHandler(self)
    self.ui.m_titleLabel:setString(getLang("52665724"))
    self.ui.m_lbDesc:setString(getLang("52665797"))
    self:setData(data)
    self:addParticle()
    return true
end

function SpringFestivalSkyEvent2View:setData(data)
    if data and next(data) then
        if data.icon then
            self.ui.m_itemIcon:setSpriteFrame(CCLoadSprite:call("getSF", data.icon))
        end
    end

    cc.UserDefault:getInstance():setBoolForKey("SkyEvent2_value", true)
	cc.UserDefault:getInstance():flush()
end

function SpringFestivalSkyEvent2View:onEnter()
end
function SpringFestivalSkyEvent2View:onExit( ... )	
end

function SpringFestivalSkyEvent2View:onTouchBegan(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        return true
    end

    return false
end

function SpringFestivalSkyEvent2View:onTouchMoved(x, y)

end

function SpringFestivalSkyEvent2View:onTouchEnded(x, y)
    if not touchInside(self.ui.m_buildBG, x, y) then
        self:call("closeSelf")
    end
end

function SpringFestivalSkyEvent2View:onCloseButtonClick()
    self:call("closeSelf")
end

function SpringFestivalSkyEvent2View:addParticle()
    if self.ui.m_particleNode then
        self.ui.m_particleNode:removeAllChildren()
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local plistPath = rootPath .. "skinparticle/a10caihualiziz_kuai.plist"
        local particle = ParticleController:call("createParticleForLua", plistPath)
        if particle then
            self.ui.m_particleNode:addChild(particle)
        end
    end
end

return SpringFestivalSkyEvent2View