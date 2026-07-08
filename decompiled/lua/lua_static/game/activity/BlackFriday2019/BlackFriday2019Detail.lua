
local superClass = require("game.WelfareIntegrate.dailyRecharge.rewardDetail.DailyRechargeDetailView")
local BlackFriday2019Detail = class("BlackFriday2019Detail", superClass)

function BlackFriday2019Detail:create( param, goldNum, itemData )
    local view = BlackFriday2019Detail.new()
    view.initView = self.initView
    Drequire("game.WelfareIntegrate.dailyRecharge.rewardDetail.DailyRechargeDetailView_ui"):create(view, 0)
    
    if view:initView(param, goldNum, itemData) then
        return view
    end
    return false
end

function BlackFriday2019Detail:initView( param, goldNum, itemData )
    superClass.initView(self,param)

    local pic_h = self:tryShowAvatar(itemData)
    if pic_h then
        self:setListHeight(self.ui.m_infoList:getContentSize(  ).height - pic_h + 50)
    end
    -- self:handleOtherCoins(goldNum)
    return true
end

function BlackFriday2019Detail:getBgFrame( itemData )
    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"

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
    if curLanguage then
        local cfg_file = self.rootPath .. "/resources/"..popImg.."_localize.lua"--"LiBao_sh_test.lua"--
        local localizeList = nil
        if cc.FileUtils:getInstance():isFileExist(cfg_file) then
            localizeList = require("resources/"..popImg.."_localize.lua")
        end
        if localizeList then
            if localizeList[curLanguage] then
                loadLuaResource(self.rootPath .. "/resources/"..popImg.."_localize".. localizeList[curLanguage] ..".plist")
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_localize"..localizeList[curLanguage]..".png")
            end
        else
            loadLuaResource(self.rootPath .. "/resources/"..popImg.."_localize.plist")
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.jpg")
            if frame == nil then
                frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_"..curLanguage.."_view_v4.png")
            end
        end
    end

    if not frame then
        loadLuaResource(self.rootPath .. "/resources/"..popImg..".plist")
        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.jpg");
        if nil == frame then
            frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(popImg.."_view_v4.png");
        end
    end

    if not frame then
        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("lbv4_morentu.png")
    end

    if not frame then
        -- 再为空取默认图片
        frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("c513_lbv4_morentu.png")
    end

    return frame
end

function BlackFriday2019Detail:tryShowAvatar( itemData )
    if itemData.para6 and itemData.para6 ~= "" then
        local real_h

        local topLine = self.ui.m_TipNode:getPositionY() + 10

        local bgFrame = self:getBgFrame(itemData)

        local pa = self.ui.m_infoList:getParent(  )

        if bgFrame then
            local spr = cc.Sprite:createWithSpriteFrame(bgFrame)
            pa:addChild(spr)

            local need_w = self.ui.m_infoList:getContentSize(  ).width
            local real_w = spr:getContentSize(  ).width

            local ts = need_w / real_w
            spr:setScale( ts )

            real_h = spr:getContentSize(  ).height * ts

            local off_y = topLine - real_h/2

            spr:setPositionY( off_y )
        end

        local avatarTbl = string.split(itemData.para6, "|")
        for i, avatarInfo in pairs(avatarTbl) do
            if avatarInfo ~= "" then
                
                local tbl = string.split(avatarInfo, ",")

                local ori_pos = cc.p(-320,-110)
                if tbl[1] ~= "" then
                    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(tbl[1],tbl)
                    pa:addChild(avatarShow)
                    if tbl[2] then
                        avatarShow:setPositionX(ori_pos.x + tonumber(tbl[2]))
                    end
                    if tbl[3] then
                        avatarShow:setPositionY(ori_pos.y + tonumber(tbl[3]))
                    end
                    if tbl[4] then
                        avatarShow:setScale(tonumber(tbl[4]))
                    end

                end
            end
        end

        return real_h
    end
end

function BlackFriday2019Detail:setListHeight( height )
    self.ui.m_infoList.m_oriH = self.ui.m_infoList.m_oriH or self.ui.m_infoList:getContentSize(  ).height
    self.ui.m_infoList:setContentSize( cc.size(self.ui.m_infoList:getContentSize(  ).width,
        height) )
    self.ui.m_infoList:setPositionY( self.ui.m_infoList:getPositionY(  ) + (height - self.ui.m_infoList.m_oriH) )

    self.ui.m_listTableView:setViewSize(self.ui.m_infoList:getContentSize(  ))
    self.ui.m_listTableView:reloadData()
end

function BlackFriday2019Detail:handleOtherCoins( goldNum )
    local strValue = getLang("9800080",goldNum)
    local ts = cc.size(500,72)
    local tcolor = cc.c3b(239,194,106)
    local fs = 20
    local resLabel = utils.getExtendClass("adaptLabelTTF").create(strValue,ts,{tcolor,fs})
    self.ui.m_belowNode:addChild(resLabel)
    resLabel:setPosition(cc.p(5,-280))
end

return BlackFriday2019Detail