---
--- Created by pengzhou.
--- DateTime: 2018/4/25 下午8:52
---


local AllServerRankDetailCell = class("AllServerRankDetailCell", function()
    return cc.Layer:create()
end)


function AllServerRankDetailCell:create(idx)
    local view = AllServerRankDetailCell.new()
    Drequire("game.activity.AllServerRank.AllServerRankDetailCell_ui"):create(view, 0)
    return view
end

function AllServerRankDetailCell:refreshCell(info , idx)
    --self.ui.m_titleLabel:setString(getLang(info.title))
    self.m_info = info
    self.ui.m_rankLabel:setString(tostring(idx + 4))
    self.ui.m_numLabel:setString(CC_CMDITOA(info.val))

    -- 玩家是否隐藏名字
    if info.hideKing == "1" then
        self.ui.m_pNameLabel:setString(getLang("140473")) --  140473=领主ID已隐藏
    else
        self.ui.m_pNameLabel:setString(info.name)
    end

    local str = nil

    if info.hideKing == "1" then

    else
        if info.serverId and info.serverId ~= "" then
            str = info.serverId
        end

        if info.allianceShortName and info.allianceShortName ~= "" then
            if str and str ~= "" then
                str = str .. "\n" .. info.allianceShortName
            else
                str = info.allianceShortName
            end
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

    -- local head = CCLoadSprite:call("createSprite", pic)
    -- head:setScale(0.5)
    local picfraId = ""
    if info.picfraId and info.picfraId ~= "" then 
        picfraId = info.picfraId
    end

    local head = CCCommonUtilsForLua:call("makeUserHeadIcon",info.uid, pic, picfraId, 0, 55)
    self.ui.m_headNode:addChild(head)


end

function AllServerRankDetailCell:onClickPicBtn(pSender, event)

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GeneralsPopupView"), "name")
    dict:setObject(CCString:create(self.m_info.uid), "uid")
    LuaController:call("openPopViewInLua", dict)
end


return AllServerRankDetailCell