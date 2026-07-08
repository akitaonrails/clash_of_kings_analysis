local VoidBattlefieldCountryTile = class("VoidBattlefieldCountryTile", function()
    return cc.Layer:create()
end)

VoidBattlefieldCountryTile.__index = VoidBattlefieldCountryTile
function VoidBattlefieldCountryTile:create(params)
    local ret = VoidBattlefieldCountryTile.new()
    require("game.VoidBattlefield.VoidBattlefieldCountryTile_ui"):create(ret)
    if ret then 
    	ret:initView(params)
    end
    return ret
end

function VoidBattlefieldCountryTile:initView(params)
    -- 该国家不存在
    if tonumber(params.countryInfo.kingdomid) < 0 then
        self.ui.m_layerCountry:setVisible(false)
        self.ui.m_linePoint:setVisible(true)
        return
    end
    self.m_kingdomId = params.countryInfo.kingdomid
    self.m_kingdomName = params.countryInfo.kingdomname
    self.m_belongId = params.countryInfo.belong
    self.warState = params.warState
    
    self.ui.m_lblKingName:setString(self.m_kingdomName)
    local pic = "server_1.png"
    if params.countryInfo.kingdomid ~= nil then
        local tbl = VoidBattlefieldController.getInstance():getServerInfo(tonumber(params.countryInfo.kingdomid))
        if tbl.cityIconIndex then 
            pic = string.format("server_%d.png",tbl.cityIconIndex)
        end
    end
    self.ui.m_sprCountry:setSpriteFrame(CCLoadSprite:call("loadResource", pic))
    self.ui.m_sprMainCityBg:setSpriteFrame(CCLoadSprite:call("loadResource", "lmbj_icon_bk.png"))
    self.ui.m_sprMainCity:setSpriteFrame(CCLoadSprite:call("loadResource", "lmbj_icon_01.png"))

    -- 王国状态
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local selfServerId = playerInfo:getProperty("selfServerId")
    self.ui.m_lblServerName:setColor(cc.c3b(151, 132, 97))
    self.ui.m_lblKingName:setColor(cc.c3b(184, 172, 132))
    if tonumber(self.m_belongId) > 0 then
        local belongStr = "#" .. self.m_kingdomId .. "(" .. _lang_1("4514137", "#" .. self.m_belongId) .. ")"
        self.ui.m_lblServerName:setString(belongStr)
        self.ui.m_layerMainCity:setVisible(false)
        if tonumber(self.m_kingdomId) == selfServerId or tonumber(self.m_belongId) == selfServerId then
            self.ui.m_lblServerName:setColor(cc.c3b(239, 12, 0))
            self.ui.m_lblKingName:setColor(cc.c3b(239, 12, 0))
        end
    else
        self.ui.m_lblServerName:setString("#"..self.m_kingdomId)
        self.ui.m_layerMainCity:setVisible(true)
        if tonumber(self.m_kingdomId) == selfServerId then
            self.ui.m_lblServerName:setColor(cc.c3b(239, 12, 0))
            self.ui.m_lblKingName:setColor(cc.c3b(239, 12, 0))
            self.ui.m_sprMainCity:setSpriteFrame(CCLoadSprite:call("loadResource", "xkmap_self.png"))
        else
            self.ui.m_sprMainCity:setSpriteFrame(CCLoadSprite:call("loadResource", "xkmap_other.png"))
        end
    end
    
    -- 色块
    -- 红 1 841561 132,21,97
    -- 蓝 2 0c3994 12,57,148
    -- 橙 3 a55728 165,87,40
    -- 绿 4 468608 70,134,8
    
    local myColor = cc.c3b(132,21,97)
    local color = tonumber(params.countryInfo.colour)
    if color == 1 then
        myColor=(cc.c3b(132,21,97))
    elseif color == 2 then
        myColor=(cc.c3b(12,57,148))
    elseif color == 3 then
        myColor=(cc.c3b(165,87,40))
    elseif color == 4 then
        myColor=(cc.c3b(70,134,8))
    end

    local x = tonumber(params.countryInfo.x) + math.floor(params.countryGrid/2)
    local y = tonumber(params.countryInfo.y) + math.floor(params.countryGrid/2)
    local indexColor = x % 3  + y % 3 * 3
    local arrPos = {ccp(115,163),ccp(135,178),ccp(123,147),
                    ccp(152,143),ccp(135,170),ccp(150,147),
                    ccp(152,163),ccp(133,170),ccp(150,148)}
    local scaleX = 1.89
    local scaleY = 2.08
    
    picColor = string.format("void_color_%d.png",indexColor)
    local frameSprColor  = CCLoadSprite:call("loadResource", picColor)
    if frameSprColor then
        self.ui.m_spr9Color:setSpriteFrame(frameSprColor)
        self.ui.m_spr9Color:setScaleX(scaleX)
        self.ui.m_spr9Color:setScaleY(scaleY)
        self.ui.m_spr9Color:setPosition(arrPos[indexColor + 1])
        self.ui.m_spr9Color:setColor(myColor)
        self.ui.m_sprColor:setOpacity(220)
	end
    
end

-- 设置城市在板块内的偏移
function VoidBattlefieldCountryTile:setCountryOffset(addOffset)
    local newPos = ccp (self.ui.m_layerCountry:getPositionX() + addOffset.x, self.ui.m_layerCountry:getPositionY() + addOffset.y)
    self.ui.m_layerCountry:setPosition(newPos)
end

function VoidBattlefieldCountryTile:onEnterFrame()

end

function VoidBattlefieldCountryTile:onEnter()
   
end

function VoidBattlefieldCountryTile:onExit()
    
end

function VoidBattlefieldCountryTile:onClickDeclaredWar()
    --功能尚未开放
    LuaController:flyHint("", "", getLang("114078")) 
end

function VoidBattlefieldCountryTile:onClickBtnCountry()
    -- 宣战阶段才能宣战 
    if self.warState ~= 2 then
        LuaController:flyHint("", "", getLang("E100366")) 
        return
    end
    
    -- 增加官职判断
    local gd = GlobalData:call("shared")
    local playerInfo = gd:getProperty("playerInfo")
    local officer = 0
    if playerInfo and playerInfo:getProperty("officer")~="" then
        officer = tonumber(playerInfo:getProperty("officer"))
    end

    -- 216000国王 216004 财政官 
    if officer<216000 or officer>216004 then
        LuaController:flyHint("", "", getLang("4514057")) 
        return
    end

    -- 自己王国没有被附属时不能对自己宣战
    if self.m_belongId =="0" and tonumber(self.m_kingdomId) == GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId") then
        LuaController:flyHint("", "", getLang("4514058")) 
        return
    end

    -- 不能对自己的附属国宣战
    if tonumber(self.m_belongId) == GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId") then
        LuaController:flyHint("", "", getLang("4514070")) 
        return
    end


    local function confirmFunc()
        local VoidBattlefieldWarCmd = Drequire("game.command.VoidBattlefieldWarCmd")
        local cmd = VoidBattlefieldWarCmd.create(self.m_kingdomId,
            function (tbl) 
                self:confirmSuccess(tbl)
            end,
            function (tbl) 
                self:confirmFail(tbl)
            end)
        cmd:send()
    end
    local strkingInfo = self.m_kingdomName .. "#" .. self.m_kingdomId
    local dialog = YesNoDialog:call("show", getLang("4514059",strkingInfo), cc.CallFunc:create(confirmFunc))
end

function VoidBattlefieldCountryTile:confirmSuccess(tbl)
    LuaController:flyHint("", "", getLang("4514060"))
    PopupViewController:call("goBackPopupView")
    local view = Drequire("game.VoidBattlefield.VoidBattlefieldDeclareWarView"):create()
    PopupViewController:call("addPopupInView", view)
end

function VoidBattlefieldCountryTile:confirmFail(tbl)
    if tbl.CODE~=nil then
        if tbl.CODE == "2000001" then
            LuaController:flyHint("", "", getLang("E100362"))
        elseif tbl.CODE == "2000002" then
            LuaController:flyHint("", "", getLang("E100363"))
        elseif tbl.CODE == "2000003" then
            LuaController:flyHint("", "", getLang("E100364"))
        elseif tbl.CODE == "2000004" then
            LuaController:flyHint("", "", getLang("E100365"))
        elseif tbl.CODE == "2000005" then
            LuaController:flyHint("", "", getLang("E100366"))
        else 
        end
    end
end

return VoidBattlefieldCountryTile