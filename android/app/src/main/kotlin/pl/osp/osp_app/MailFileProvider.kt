package pl.osp.osp_app

import androidx.core.content.FileProvider

/**
 * Udostępnia programowi pocztowemu PDF raportu (feature/108). Własna klasa,
 * żeby wpis w manifeście nie zderzył się z FileProviderem którejś wtyczki.
 */
class MailFileProvider : FileProvider()
