local MaxPropertyRankCell = class("MaxPropertyRankCell", function()
    return cc.Layer:create()
end)

-- key: 后台表 lordDetails.xml 中的数据 id
-- value: 对应的文本 dialog
local tblPropertyDialog = {
    ["46378"] = "113808", -- 步兵攻击
    ["46379"] = "113809", -- 步兵防御
    ["46380"] = "113810", -- 步兵生命
    ["46389"] = "113811", -- 骑兵攻击
    ["46390"] = "113812", -- 骑兵防御
    ["46391"] = "113813", -- 骑兵生命
    ["46397"] = "113814", -- 弓兵攻击
    ["46398"] = "113815", -- 弓兵防御
    ["46399"] = "113816", -- 弓兵生命
    ["46405"] = "113817", -- 车兵攻击
    ["46406"] = "113818", -- 车兵防御
    ["46407"] = "113819", -- 车兵生命
}

function MaxPropertyRankCell:create(idx)
    local view = MaxPropertyRankCell.new()
    Drequire("game.rank.MaxPropertyRankCell_ui"):create(view, 0)
    return view
end

function MaxPropertyRankCell:refreshCell(info , idx)
    self.m_info = info
    self.ui.m_rankLabel:setString(tostring(idx + 4))
    if info.event and tblPropertyDialog[info.event] then
        self.ui.m_titleLabel:setString(getLang(tblPropertyDialog[info.event]))
    else
        self.ui.m_titleLabel:setString("")
    end
    self.ui.m_numLabel:setString("+" .. CC_ITOA(info.val) .. "%")

    -- 玩家是否隐藏名字
    if info.hideKing == "1" then
        self.ui.m_pNameLabel:setString(getLang("140473")) -- 140473=领主ID已隐藏
    else
        local str = info.name
        if info.allianceShortName and info.allianceShortName ~= "" then
            str = "(" .. info.allianceShortName .. ") " .. str
        end
        self.ui.m_pNameLabel:setString(str)
    end

    local str = nil

    if info.hideKing == "1" then

    else
        str = getLang("138027") .. ": " -- 138027=王国
        if info.serverId and info.serverId ~= "" then
            str = str .. info.serverId
        end

        local allianceName = ""
        if info.allianceName and info.allianceName ~= "" then
            allianceName = info.allianceName
        elseif info.allianceShortName and info.allianceShortName ~= "" then
            allianceName = info.allianceShortName
        end
        if allianceName ~= "" then
            str = str .. "\n" .. getLang("102161") .. ": " .. allianceName -- 102161=联盟
        end
    end

    if str then
        self.ui.m_sNumLabel:setString(str)
    end

    self.ui.m_headNode:removeAllChildren()

    local pic = info.pic
    if not pic or pic == "0" then
        pic = "g044.png"
    else
        pic = pic .. ".png"
    end

    local picfraId = info.picfraId
    if not picfraId then 
        picfraId = 0
    end


    local picVer = info.picVer
    if not picVer then 
        picVer = 0
    end

    -- local head = CCLoadSprite:call("createSprite", pic)
    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, pic, picfraId, 0, 60)
    -- head:setScale(0.5)
    self.ui.m_headNode:addChild(head)

end

function MaxPropertyRankCell:onClickPicBtn(pSender, event)
    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GeneralsPopupView"), "name")
    dict:setObject(CCString:create(self.m_info.uid), "uid")
    LuaController:call("openPopViewInLua", dict)
end

function MaxPropertyRankCell:onRewardButtonClick(pSender, event)
    self.m_info.callback()
end

return MaxPropertyRankCell