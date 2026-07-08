-- @Author: tangwen
-- @Desc:   皮肤资源下载器
-- @Note:   None

local avatarResDownloader = class("avatarResDownloader",cc.Node)
utils.avatarResDownloader = avatarResDownloader

function avatarResDownloader:ctor( id_cfg, cb, flag_res )
    assert(not table.isNilOrEmpty(id_cfg),'id_cfg is nil')
    
    local statusId = nil
    local id_type = id_cfg.id_type
    local is_item = id_type == "goods"
    local is_status = id_type == "status"
    if is_item then
        local item_data = CCCommonUtilsForLua:getPropDictByIdGroup("goods",id_cfg.id)
        statusId = item_data.para1
    elseif is_status then
        statusId = id_cfg.id
    end

    self.m_statusId = statusId
    local xml_data = CCCommonUtilsForLua:getPropDictByIdGroup("status",statusId)
    if table.isNilOrEmpty(xml_data) then
        return
    end

    self.m_xml_data = xml_data
    self.m_cb = cb

    self.rootPath = CCFileUtils:sharedFileUtils():getWritablePath().."dresource/"
    if not flag_res then
        flag_res = xml_data.addPic and string.split(xml_data.addPic,"|")[2] or xml_data.effectart
    end


    self.m_skin_name = flag_res
    self.m_flag_res = string.join('',self.rootPath,"skinparticle/",flag_res,".config")
    
    if  tonumber(self.m_xml_data.type2)  == AvatarType_SkyCity_Skin then 
        self.m_skin_name = xml_data.effectart
        self.m_flag_res =  string.join('',self.rootPath,self.m_skin_name,".plist")
    end 

    registerNodeEventHandler(self)
    registerScriptObserver(self, self.ondownloadAvatar, MSG_DYNAMIC_DOWNLOAD_FINISH)
end

function avatarResDownloader:ondownloadAvatar(ref)
	if not AvatarController:call("isDelayAvatarEnabled") then 
		return 
	end
	if ref then 
		local avatar_name = ref:getCString()
		local from = string.find(self.m_skin_name, avatar_name) 
		if avatar_name == self.m_skin_name or from == 1 then
            unregisterScriptObserver(self, MSG_DYNAMIC_DOWNLOAD_FINISH)
            if self.m_cb then
                self.m_cb()
            end
		end
	end
end

function avatarResDownloader:onCleanup(  )
    unregisterScriptObserver(self, MSG_DYNAMIC_DOWNLOAD_FINISH)
end

function avatarResDownloader:isResExist()
    local f = cc.FileUtils:getInstance():isFileExist(self.m_flag_res)
    return f
end

function avatarResDownloader:getResNoticer(  )
    local resNoticer = self.m_resNoticer
    if not resNoticer then
        resNoticer = utils.getExtendClass("resNotReadyNotice"):create()
        self.m_resNoticer = resNoticer
    end
    return resNoticer
end

function avatarResDownloader:checkRes(  )
    if not self:isResExist() then
        self:getResNoticer():showNotice(true)
        if not self.m_req_download then
            self.m_req_download = true
        end

        AvatarController:call("downloadAvatarById", atoi(self.m_statusId))
    else
        if self.m_cb then
            self.m_cb()
        end
    end
end

return avatarResDownloader