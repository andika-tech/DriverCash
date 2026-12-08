/// Awal hari (jam 00:00) dari sebuah tanggal.
DateTime awalHari(DateTime t) => DateTime(t.year, t.month, t.day);

/// Awal hari berikutnya (batas atas yang tidak ikut dihitung).
DateTime awalHariBerikutnya(DateTime t) => DateTime(t.year, t.month, t.day + 1);