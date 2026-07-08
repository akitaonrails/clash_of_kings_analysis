local FactionWarResultCell = class("FactionWarResultCell", cc.TableViewCell)

function FactionWarResultCell:create()
    local view = FactionWarResultCell.new()
	utils.getExtendClass( "Template_ui" ):create(view,"FactionWarResultCell.ccbi",1,nil,true,{
		"onClickClose"}
	)
    view:initView()
    return view
end

function FactionWarResultCell:ctor()
end

function FactionWarResultCell:initView()
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.m_str1 = getLang("115236")
    self.m_str2 = getLang("115237")
end

function FactionWarResultCell:refreshCell(info, idx)
    dump(info, "FactionWarResultCell info is:")
    local m_info = info.info
    local myFaction = info.myFaction
    local str1
    local str2
    local index = tonumber(m_info.clashIndex)

    self.ui.m_iconNode:removeAllChildren()
    local icon = self.m_ctrl:getIconByIndex(index)
    local iconSpr = CCLoadSprite:createSprite(icon)
    self.ui.m_iconNode:addChild(iconSpr)
    local name = self.m_ctrl:getNameByIndex(index)
    self.ui.m_clashName:setString(name)

    local att = ""
    if m_info.att.faction ~= "0" then
        att = string.join("", "(", m_info.att.faction, ")", m_info.att.name)
    end
    self.ui.m_attTxt:setString(att)
    local def = ""
    if m_info.def.faction ~= "0" then
        def = string.join("", "(", m_info.def.faction, ")", m_info.def.name)
    end
    self.ui.m_defTxt:setString(def)

    if m_info.win == "0" then
        self.ui.m_resultTxt1:setColor(cc.c3b(61,164,198))
        self.ui.m_resultTxt2:setColor(cc.c3b(61,164,198))
        self.ui.m_attTxt:setColor(cc.c3b(184,172,132))
        self.ui.m_defTxt:setColor(cc.c3b(184,172,132))
        self.ui.m_timeTxt:setColor(cc.c3b(184,172,132))
        self.ui.m_resultTxt1:setString(self.m_str1)
        self.ui.m_resultTxt2:setString(self.m_str2)
    else
        self.ui.m_resultTxt1:setColor(cc.c3b(147,147,147))
        self.ui.m_resultTxt2:setColor(cc.c3b(147,147,147))
        self.ui.m_attTxt:setColor(cc.c3b(147,147,147))
        self.ui.m_defTxt:setColor(cc.c3b(147,147,147))
        self.ui.m_timeTxt:setColor(cc.c3b(147,147,147))
        self.ui.m_resultTxt1:setString(self.m_str2)
        self.ui.m_resultTxt2:setString(self.m_str1)
    end

    local dt = getWorldTime() - tonumber(m_info.showTime)
    local timeTbl = {}
    local timedt = 0
    if dt >= 24*60*60 then
        timedt = math.floor(dt / (24*60*60))
        timeTbl[#timeTbl + 1] = CC_ITOA(timedt)
        timeTbl[#timeTbl + 1] = getLang("105592")
    elseif dt >= 60*60 then
        timedt =  math.floor(dt/(60*60))
        timeTbl[#timeTbl + 1] = CC_ITOA(timedt)
        timeTbl[#timeTbl + 1] = getLang("105591")
    elseif dt >= 60 then
        timedt =  math.floor(dt/60)
        timeTbl[#timeTbl + 1] = CC_ITOA(timedt)
        timeTbl[#timeTbl + 1] = getLang("105590")
    else
        timeTbl[#timeTbl + 1] = "1"
        timeTbl[#timeTbl + 1] = getLang("105590")
    end
    timeTbl[#timeTbl + 1] = " "
    timeTbl[#timeTbl + 1] = getLang("105593")
    local txt  = table.concat(timeTbl, "")
    self.ui.m_timeTxt:setString(txt)
end



return FactionWarResultCell