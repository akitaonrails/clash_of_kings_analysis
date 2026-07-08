--[[
    EventCenterLibaoCell
    赛事中心主界面-礼包Cell
]]

local AdCellSize = cc.size(640, 200)
local ModifyLibaoMgrInst = require("game.LiBao.ModifyLibaoMgrV1").getInstance()
local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")

local EventCenterLibaoCell = class("EventCenterLibaoCell", function()
    return CCTableViewCell:new()
end)

function EventCenterLibaoCell:create(param)
    local view = EventCenterLibaoCell.new()
    Drequire("game.EventCenter.EventCenterLibaoCell_ui"):create(view)
    if view:initView(param) then
        return view
    end
end

function EventCenterLibaoCell:initView(param)
    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    self.m_param = param
    if param and param.itemData then
        self.libaoId = param.itemData.id
        LibaoLocalizationController:parseBgSetting(param.itemData.id, param.itemData.para8)
    end

    self.m_tabTag_ = 1012
    CCLoadSprite:call("loadDynamicResourceByName", "libao_face")
    CCLoadSprite:call("loadDynamicResourceByName", "LibaoGaiBanV1_face")
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 8, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 513, true)

    self.viewSize = param.viewSize or AdCellSize
    self.showType = param.showType or 0

    local offset = 0
    self:setContentSize(self.viewSize)

    self:refresh(param)

    return true
end

function EventCenterLibaoCell:refresh(param)
    param = param or self.m_param
    if table.isNilOrEmpty(param) then
        return
    end
    self.m_param = param
    self.m_sameGroupData = ModifyLibaoMgrInst:getSameGroupData(param.itemData,self.m_libaoList)
    self.m_buyTargetItemId = nil
    if param then
        self.itemData = param.itemData
        if param.m_canBuy ~= nil then
            self.m_canBuy = param.m_canBuy
        end
        self.m_buyTargetItemId = param.buyTargetItemId
    end
    if param and param.itemData then
        self.libaoId = param.itemData.id
        LibaoLocalizationController:parseBgSetting(param.itemData.id, param.itemData.para8)
    end
    
    local itemData = self.itemData
    self.ui.m_titleSpr:removeAllChildren()
    if itemData.id == - 1 then
        -- 走默认界面
        local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_morentu.png")
        self.ui.m_titleSpr:setSpriteFrame(frame)
        self.ui.m_titleLabel:setString(getLang(itemData.name))
    else
        -- 名称
        self.ui.m_titleLabel:setString(getLang(itemData.name) .. (itemData._testFlag and itemData._testFlag or ""))
        local popImg = itemData.popup_image
        -- 背景图
        local curLanguage = LocalController:call("getLanguageFileName")
        if curLanguage == "zh_CN" then
            curLanguage = "CN"
        elseif curLanguage == "zh_TW" then
            curLanguage = "TW"
        else
            curLanguage = string.upper(curLanguage)
        end

        local frame
        local rootPath = string.join("", self.rootPath, "/resources/", popImg)
        if curLanguage then
            local cfg_file = string.join("", self.rootPath, "/resources/", popImg, "_localize.lua")

            local localizeList = nil
            if cc.FileUtils:getInstance():isFileExist(cfg_file) then
                localizeList = require(string.join("", "resources/", popImg, "_localize.lua"))
            end
            if localizeList then
                if localizeList[curLanguage] then
                    local resFile = string.join("", rootPath, "_localize", localizeList[curLanguage], ".plist")
                    if cc.FileUtils:getInstance():isFileExist(resFile) then
                        loadLuaResource(resFile)
                        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(string.join("", popImg, "_localize", localizeList[curLanguage], ".png"))
                    end
                end
            else
                local resFile = rootPath.."_localize.plist"
                if cc.FileUtils:getInstance():isFileExist(resFile) then
                    loadLuaResource(resFile)
                    frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(string.join("", popImg, "_", curLanguage, "_view_v4.jpg"))
                    if frame == nil then
                        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(string.join("", popImg, "_", curLanguage, "_view_v4.png"))
                    end
                end
            end
        end

        if not frame then
            local resFile = rootPath..".plist"
            if cc.FileUtils:getInstance():isFileExist(resFile) then
                loadLuaResource(resFile)
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.jpg");
                if nil == frame then
                    frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.png");
                end
            end
        end

        if not frame then
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("lbv4_morentu.png")
        end

        if not frame then
            -- 再为空取默认图片
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_morentu.png")
        end

        self.ui.m_titleSpr:setSpriteFrame(frame)

        if itemData.para6 and itemData.para6 ~= "" then
            local avatarTbl = string.split(itemData.para6, "|")
            for i, avatarInfo in pairs(avatarTbl) do
                if avatarInfo ~= "" then
                    local tbl = string.split(avatarInfo, ",")
                    if tbl[1] ~= "" then
                        local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(tbl[1],tbl)
                        self.ui.m_titleSpr:addChild(avatarShow)
                        if tbl[2] then
                            avatarShow:setPositionX(tonumber(tbl[2]))
                        end
                        if tbl[3] then
                            avatarShow:setPositionY(tonumber(tbl[3]))
                        end
                        if tbl[4] then
                            avatarShow:setScale(tonumber(tbl[4]))
                        end
                    end
                end
            end
        end
    end
end


function EventCenterLibaoCell:onEnter()

end

function EventCenterLibaoCell:onExit()

end

return EventCenterLibaoCell

